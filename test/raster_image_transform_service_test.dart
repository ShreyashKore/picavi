import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:oiv/viewer/data/services/png_metadata.dart';
import 'package:oiv/viewer/data/services/raster_image_transform_service.dart';
import 'package:oiv/viewer/domain/services/image_transform_service.dart';
import 'package:path/path.dart' as p;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// A 40×20 JPEG, optionally with an EXIF orientation tag and a camera make.
  Uint8List jpeg({int? orientation, String? make}) {
    final image = img.Image(width: 40, height: 20)
      ..exif.imageIfd.orientation = orientation;
    if (make != null) {
      image.exif.imageIfd['Make'] = img.IfdValueAscii(make);
    }
    if (orientation == null && make == null) {
      image.exif.clear();
    }
    return img.encodeJpg(image);
  }

  Future<ui.Size> decodedSize(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    return ui.Size(frame.image.width.toDouble(), frame.image.height.toDouble());
  }

  int? orientationOf(Uint8List bytes) =>
      img.decodeJpgExif(bytes)?.imageIfd.orientation;

  group('composeOrientation', () {
    test('adds clockwise turns and keeps mirroring', () {
      expect(composeOrientation(1, 1), 6);
      expect(composeOrientation(6, 1), 3);
      expect(composeOrientation(3, 1), 8);
      expect(composeOrientation(8, 1), 1);
      expect(composeOrientation(1, 3), 8);
      expect(composeOrientation(2, 1), 7);
      expect(composeOrientation(7, 2), 5);
      expect(composeOrientation(4, 2), 2);
    });

    test('treats unknown values as upright', () {
      expect(composeOrientation(0, 1), 6);
      expect(composeOrientation(42, 2), 3);
    });
  });

  group('rotateJpegOrientation', () {
    test('edits only the orientation bytes of existing EXIF', () {
      final original = jpeg(orientation: 1, make: 'TestCam');

      final rotated = rotateJpegOrientation(original, 1)!;

      expect(orientationOf(rotated), 6);
      expect(rotated.length, original.length);
      var differingBytes = 0;
      for (var i = 0; i < original.length; i++) {
        if (original[i] != rotated[i]) {
          differingBytes += 1;
        }
      }
      expect(differingBytes, lessThanOrEqualTo(2));
      expect(
        img.decodeJpgExif(rotated)?.imageIfd['Make']?.toString(),
        'TestCam',
      );
    });

    test('adds an orientation tag to a JPEG without EXIF', () {
      final original = jpeg();
      expect(img.decodeJpgExif(original)?.isEmpty ?? true, isTrue);

      final rotated = rotateJpegOrientation(original, 3)!;

      expect(orientationOf(rotated), 8);
    });

    test('leaves EXIF without an orientation tag alone', () {
      final original = jpeg(make: 'TestCam');

      expect(rotateJpegOrientation(original, 1), isNull);
    });

    test('rejects data that is not a JPEG', () {
      expect(
        rotateJpegOrientation(Uint8List.fromList([1, 2, 3, 4]), 1),
        isNull,
      );
    });

    test("Flutter's decoder honours the new orientation", () async {
      final rotated = rotateJpegOrientation(jpeg(orientation: 1), 1)!;

      final size = await decodedSize(rotated);

      expect(size, const ui.Size(20, 40));
    });
  });

  group('rotating a PNG', () {
    /// A 40×20 PNG with metadata the encoder can't write: gamma, DPI, EXIF
    /// and a modification time before the pixels, international text after.
    Uint8List pngWithMetadata() {
      final image = img.Image(width: 40, height: 20);
      for (final pixel in image) {
        pixel.setRgb(pixel.x * 6, pixel.y * 12, 0);
      }
      final plain = img.encodePng(image);
      const headerEnd = 8 + 25;
      final end = plain.length - 12;
      return Uint8List.fromList([
        ...plain.sublist(0, headerEnd),
        ...pngChunk('gAMA', [0, 0, 0xB1, 0x8F]),
        ...pngChunk('pHYs', [0, 0, 0, 100, 0, 0, 0, 200, 1]),
        ...pngChunk('eXIf', 'MM\x00*\x00\x00\x00\x08\x00\x00'.codeUnits),
        ...pngChunk('tIME', [7, 234, 1, 2, 3, 4, 5]),
        ...plain.sublist(headerEnd, end),
        ...pngChunk(
          'iTXt',
          'XML:com.adobe.xmp\x00\x00\x00\x00\x00<x/>'.codeUnits,
        ),
        ...plain.sublist(end),
      ]);
    }

    /// Each chunk's type and data, in order.
    List<(String, List<int>)> chunksOf(Uint8List png) {
      final data = ByteData.sublistView(png);
      final chunks = <(String, List<int>)>[];
      for (var offset = 8; offset < png.length;) {
        final length = data.getUint32(offset);
        chunks.add((
          String.fromCharCodes(png, offset + 4, offset + 8),
          png.sublist(offset + 8, offset + 8 + length),
        ));
        offset += 12 + length;
      }
      return chunks;
    }

    test('keeps the metadata and rotates the pixels exactly', () async {
      final original = pngWithMetadata();

      final rotated = rotateEncodedImage(original, '.png', 1)!;

      final before = img.decodePng(original)!;
      final after = img.decodePng(rotated)!;
      expect((after.width, after.height), (20, 40));
      for (final pixel in after) {
        expect(
          pixel,
          before.getPixel(pixel.y, before.height - 1 - pixel.x),
          reason: '(${pixel.x}, ${pixel.y})',
        );
      }
      expect(await decodedSize(rotated), const ui.Size(20, 40));

      final types = [for (final (type, _) in chunksOf(rotated)) type];
      expect(types.first, 'IHDR');
      expect(types.last, 'IEND');
      expect(types, containsAll(['gAMA', 'pHYs', 'eXIf', 'iTXt']));
      expect(types, isNot(contains('tIME')));
      expect(types.indexOf('eXIf'), lessThan(types.indexOf('IDAT')));
      expect(types.indexOf('iTXt'), greaterThan(types.lastIndexOf('IDAT')));
    });

    test('swaps the DPI axes on odd turns only', () {
      List<int> physOf(Uint8List png) =>
          chunksOf(png).firstWhere((chunk) => chunk.$1 == 'pHYs').$2;

      final original = pngWithMetadata();

      expect(physOf(rotateEncodedImage(original, '.png', 1)!), [
        0, 0, 0, 200, 0, 0, 0, 100, 1, //
      ]);
      expect(physOf(rotateEncodedImage(original, '.png', 2)!), [
        0, 0, 0, 100, 0, 0, 0, 200, 1, //
      ]);
    });
  });

  group('RasterImageTransformService', () {
    late Directory directory;
    final service = RasterImageTransformService();

    setUp(() async {
      directory = await Directory.systemTemp.createTemp('oiv_rotate');
    });

    tearDown(() async {
      await directory.delete(recursive: true);
    });

    test('rotates a PNG in place and leaves no temp file', () async {
      final path = p.join(directory.path, 'wide.png');
      await File(
        path,
      ).writeAsBytes(img.encodePng(img.Image(width: 40, height: 20)));

      final result = await service.saveRotation(path, 1);

      expect(result, RotationSaveResult.saved);
      final saved = img.decodePng(await File(path).readAsBytes())!;
      expect((saved.width, saved.height), (20, 40));
      expect(directory.listSync(), hasLength(1));
    });

    test('rotates a JPEG on disk via its orientation tag', () async {
      final path = p.join(directory.path, 'photo.jpg');
      await File(path).writeAsBytes(jpeg(orientation: 6));

      final result = await service.saveRotation(path, 1);

      expect(result, RotationSaveResult.saved);
      expect(orientationOf(await File(path).readAsBytes()), 3);
    });

    test('reports unsupported formats without touching the file', () async {
      final path = p.join(directory.path, 'anim.webp');
      await File(path).writeAsBytes(<int>[1, 2, 3]);

      expect(service.canSaveRotation(path), isFalse);
      expect(
        await service.saveRotation(path, 1),
        RotationSaveResult.unsupportedFormat,
      );
      expect(await File(path).readAsBytes(), <int>[1, 2, 3]);
    });

    test('fails safely on a corrupt file', () async {
      final path = p.join(directory.path, 'broken.png');
      await File(path).writeAsBytes(<int>[1, 2, 3]);

      expect(await service.saveRotation(path, 1), RotationSaveResult.failed);
      expect(await File(path).readAsBytes(), <int>[1, 2, 3]);
    });
  });
}
