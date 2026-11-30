import 'dart:typed_data';

import 'package:flutter/foundation.dart';

const List<int> _pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];

/// Colour chunks. The PNG spec marks them unsafe to copy after the pixels
/// change, but a quarter turn doesn't change any colours.
const Set<String> _colourChunks = {
  'gAMA',
  'cHRM',
  'sRGB',
  'iCCP',
  'cICP',
  'mDCV',
  'cLLI',
};

/// Returns [rotated], a quarter-turned re-encoding of [original], carrying
/// [original]'s metadata: every chunk the PNG spec marks safe to copy (EXIF,
/// XMP and other text, DPI, …) plus the colour chunks. Pixel and layout
/// chunks come from [rotated]. [swapAxes] swaps the DPI for odd turns.
///
/// Returns null if either file can't be parsed, or if encoding turned a grey
/// image into colour (or back), which a copied colour profile wouldn't fit.
Uint8List? copyPngMetadata({
  required Uint8List original,
  required Uint8List rotated,
  required bool swapAxes,
}) {
  final source = _readChunks(original);
  final target = _readChunks(rotated);
  if (source == null ||
      target == null ||
      _isGrey(source.first) != _isGrey(target.first)) {
    return null;
  }

  // Keep each metadata chunk on the same side of the pixel data.
  final firstData = source.indexWhere((chunk) => chunk.type == 'IDAT');
  final before = <Uint8List>[];
  final after = <Uint8List>[];
  for (final (index, chunk) in source.indexed) {
    if (!_isMetadata(chunk)) {
      continue;
    }
    final bytes = chunk.type == 'pHYs' && swapAxes
        ? _swapPhysAxes(chunk.bytes)
        : chunk.bytes;
    (index < firstData ? before : after).add(bytes);
  }

  // IHDR … IEND without the encoder's own metadata.
  final layout = [
    for (final chunk in target)
      if (!_isMetadata(chunk)) chunk.bytes,
  ];
  final builder = BytesBuilder(copy: false)
    ..add(_pngSignature)
    ..add(layout.first);
  before.forEach(builder.add);
  layout.sublist(1, layout.length - 1).forEach(builder.add);
  after.forEach(builder.add);
  builder.add(layout.last);
  return builder.takeBytes();
}

class _Chunk {
  const _Chunk(this.type, this.bytes);

  final String type;

  /// The whole chunk: length, type, data and CRC.
  final Uint8List bytes;
}

/// Ancillary chunks that describe the image rather than lay out its pixels.
bool _isMetadata(_Chunk chunk) {
  final isAncillary = (chunk.type.codeUnitAt(0) & 0x20) != 0;
  final isSafeToCopy = (chunk.type.codeUnitAt(3) & 0x20) != 0;
  return isAncillary && (isSafeToCopy || _colourChunks.contains(chunk.type));
}

/// Whether the IHDR's colour type has no colour bit (grey or grey + alpha).
bool _isGrey(_Chunk header) => (header.bytes[8 + 9] & 2) == 0;

/// The chunks from IHDR to IEND, or null if [png] isn't a whole PNG.
List<_Chunk>? _readChunks(Uint8List png) {
  if (png.length < 8) {
    return null;
  }
  for (var i = 0; i < 8; i++) {
    if (png[i] != _pngSignature[i]) {
      return null;
    }
  }

  final data = ByteData.sublistView(png);
  final chunks = <_Chunk>[];
  var offset = 8;
  while (offset + 12 <= png.length) {
    final end = offset + 12 + data.getUint32(offset);
    if (end > png.length) {
      return null;
    }
    final type = String.fromCharCodes(png, offset + 4, offset + 8);
    chunks.add(_Chunk(type, Uint8List.sublistView(png, offset, end)));
    offset = end;
    if (type == 'IEND') {
      final isValid =
          chunks.first.type == 'IHDR' &&
          chunks.first.bytes.length == 12 + 13 &&
          chunks.any((chunk) => chunk.type == 'IDAT');
      return isValid ? chunks : null;
    }
  }
  return null;
}

/// A pHYs chunk with its x and y pixels-per-unit swapped.
Uint8List _swapPhysAxes(Uint8List chunk) {
  if (chunk.length != 12 + 9) {
    return chunk;
  }
  return pngChunk('pHYs', [
    ...chunk.sublist(12, 16),
    ...chunk.sublist(8, 12),
    chunk[16],
  ]);
}

/// A whole PNG chunk: length, [type], [data] and CRC.
@visibleForTesting
Uint8List pngChunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  final chunk = Uint8List(4 + body.length + 4)..setAll(4, body);
  ByteData.sublistView(chunk)
    ..setUint32(0, data.length)
    ..setUint32(chunk.length - 4, _crc32(body));
  return chunk;
}

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
