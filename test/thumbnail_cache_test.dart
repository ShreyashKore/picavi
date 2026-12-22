import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:oiv/editor/domain/entities/edit_operation.dart';
import 'package:oiv/editor/domain/entities/image_edits.dart';
import 'package:oiv/library/data/services/thumbnail_cache.dart';
import 'package:oiv/library/domain/entities/catalog_image.dart';
import 'package:path/path.dart' as p;

import 'support/editor_fakes.dart';

void main() {
  late Directory directory;
  late FakePixelSource pixels;
  late ThumbnailCache cache;
  const stamp = FileStamp(10, 1000);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('oiv_thumbs');
    pixels = FakePixelSource(gradientImage(80, 40));
    cache = ThumbnailCache(directory.path, pixelSource: pixels);
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  test('makes a thumbnail once, then serves it from disk', () async {
    final first = await cache.thumbnail('/a/1.jpg', stamp, ImageEdits.none);
    final second = await ThumbnailCache(
      directory.path,
      pixelSource: pixels,
    ).thumbnail('/a/1.jpg', stamp, ImageEdits.none);

    expect(img.decodeJpg(first!)!.width, 80);
    expect(second, first);
    expect(pixels.loads, [('/a/1.jpg', ThumbnailCache.size)]);
  });

  test('concurrent requests for one photo decode it once', () async {
    await Future.wait([
      for (var i = 0; i < 5; i++)
        cache.thumbnail('/a/1.jpg', stamp, ImageEdits.none),
    ]);

    expect(pixels.loads, hasLength(1));
  });

  test('edits and file changes give a new thumbnail', () async {
    const rotated = ImageEdits([RotateEdit(1)]);
    expect(
      cache.keyFor('/a/1.jpg', stamp, ImageEdits.none),
      isNot(cache.keyFor('/a/1.jpg', stamp, rotated)),
    );
    expect(
      cache.keyFor('/a/1.jpg', stamp, ImageEdits.none),
      isNot(
        cache.keyFor('/a/1.jpg', const FileStamp(10, 2000), ImageEdits.none),
      ),
    );

    final bytes = await cache.thumbnail('/a/1.jpg', stamp, rotated);
    expect(img.decodeJpg(bytes!)!.height, 80);
  });

  test('undecodable photos give null and nothing is stored', () async {
    pixels.image = null;

    expect(await cache.thumbnail('/a/1.jpg', stamp, ImageEdits.none), isNull);
    expect(directory.listSync(), isEmpty);
  });

  test('measures stored thumbnails only', () async {
    expect(await cache.sizeInBytes(), 0);

    final first = await cache.thumbnail('/a/1.jpg', stamp, ImageEdits.none);
    final second = await cache.thumbnail('/a/2.jpg', stamp, ImageEdits.none);
    File(p.join(directory.path, 'other.txt')).writeAsStringSync('not ours');

    expect(await cache.sizeInBytes(), first!.length + second!.length);
  });

  test('a missing folder is empty and clears fine', () async {
    final missing = ThumbnailCache(p.join(directory.path, 'missing'));

    expect(await missing.sizeInBytes(), 0);
    expect(await missing.clear(), isTrue);
  });

  test('clears, then makes and stores thumbnails again', () async {
    await cache.thumbnail('/a/1.jpg', stamp, ImageEdits.none);

    // Another instance, as in Settings while the library is open.
    expect(await ThumbnailCache(directory.path).clear(), isTrue);
    expect(await cache.sizeInBytes(), 0);

    final again = await cache.thumbnail('/a/1.jpg', stamp, ImageEdits.none);
    expect(pixels.loads, hasLength(2));
    expect(await cache.sizeInBytes(), again!.length);
  });

  test('clearing while thumbnails are made loses none of them', () async {
    final making = [
      for (var i = 0; i < 12; i++)
        cache.thumbnail('/a/$i.jpg', stamp, ImageEdits.none),
    ];
    for (var i = 0; i < 3; i++) {
      expect(await cache.clear(), isTrue);
    }

    expect(await Future.wait(making), everyElement(isNotNull));
  });

  test('never touches linked or unknown files', () async {
    final outside = await Directory.systemTemp.createTemp('oiv_outside');
    addTearDown(() => outside.delete(recursive: true));
    final name = '${'a' * 40}.jpg';
    final photo = File(p.join(outside.path, name))..writeAsStringSync('photo');
    final unknown = File(p.join(directory.path, 'other.txt'))
      ..writeAsStringSync('not ours');
    Link(p.join(directory.path, 'aa')).createSync(outside.path);
    Directory(p.join(directory.path, 'bb')).createSync();
    Link(p.join(directory.path, 'bb', name)).createSync(photo.path);

    expect(await cache.sizeInBytes(), 0);
    expect(await cache.clear(), isTrue);
    expect(photo.existsSync(), isTrue);
    expect(unknown.existsSync(), isTrue);
  }, skip: Platform.isWindows ? 'links need extra rights' : false);

  test('reports what it could not read or delete', () async {
    await cache.thumbnail('/a/1.jpg', stamp, ImageEdits.none);
    final folder = File(
      cache.fileFor(cache.keyFor('/a/1.jpg', stamp, ImageEdits.none)),
    ).parent.path;
    addTearDown(() => Process.run('chmod', ['700', folder]));

    await Process.run('chmod', ['500', folder]);
    expect(await cache.clear(), isFalse);
    expect(await cache.sizeInBytes(), greaterThan(0));

    await Process.run('chmod', ['000', folder]);
    expect(await cache.clear(), isFalse);
    expect(await cache.sizeInBytes(), isNull);
  }, skip: Platform.isWindows ? 'uses chmod' : false);
}
