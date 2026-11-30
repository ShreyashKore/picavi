import 'dart:math' as math;
import 'dart:ui' show Offset, Size;

import '../../domain/entities/edit_operation.dart';

enum CropHandle {
  topLeft,
  top,
  topRight,
  right,
  bottomRight,
  bottom,
  bottomLeft,
  left,
  move;

  bool get isCorner =>
      this == topLeft ||
      this == topRight ||
      this == bottomRight ||
      this == bottomLeft;

  bool get movesLeft => this == topLeft || this == left || this == bottomLeft;
  bool get movesRight =>
      this == topRight || this == right || this == bottomRight;
  bool get movesTop => this == topLeft || this == top || this == topRight;
  bool get movesBottom =>
      this == bottomLeft || this == bottom || this == bottomRight;
}

/// Crop shapes, named after the print sizes Picasa offered.
enum CropAspectPreset {
  free,
  original,
  square,
  print4x6,
  print5x7,
  print8x10,
  wide16x9;

  /// Width ÷ height in landscape form, or null for a free crop.
  double? landscapeRatio(Size imageSize) => switch (this) {
    free => null,
    original =>
      math.max(imageSize.width, imageSize.height) /
          math.min(imageSize.width, imageSize.height),
    square => 1,
    print4x6 => 3 / 2,
    print5x7 => 7 / 5,
    print8x10 => 5 / 4,
    wide16x9 => 16 / 9,
  };

  /// Width ÷ height for the requested orientation, or null for free.
  double? ratio(Size imageSize, {required bool portrait}) {
    final landscape = landscapeRatio(imageSize);
    if (landscape == null) {
      return null;
    }
    return portrait ? 1 / landscape : landscape;
  }
}

/// The largest crop with [aspect] (width ÷ height, in pixels) centred in an
/// image of [imageSize].
NormalizedRect centeredCrop(double aspect, Size imageSize) {
  final imageAspect = imageSize.width / imageSize.height;
  if (imageAspect > aspect) {
    final width = aspect / imageAspect;
    return NormalizedRect((1 - width) / 2, 0, (1 + width) / 2, 1);
  }
  final height = imageAspect / aspect;
  return NormalizedRect(0, (1 - height) / 2, 1, (1 + height) / 2);
}

/// [start] after dragging [handle] by ([dx], [dy]) in normalised units. With
/// an [aspect] the shape is kept: a corner drag pins the opposite corner, an
/// edge drag pins the opposite edge and grows or shrinks the other side about
/// its centre. The rectangle never leaves the image or shrinks below [minSize]
/// of the image's shorter side.
NormalizedRect dragCrop(
  NormalizedRect start,
  CropHandle handle,
  double dx,
  double dy, {
  required Size imageSize,
  double? aspect,
  double minSize = 0.05,
}) {
  final w = imageSize.width;
  final h = imageSize.height;
  var left = start.left * w;
  var top = start.top * h;
  var right = start.right * w;
  var bottom = start.bottom * h;
  final moveX = dx * w;
  final moveY = dy * h;
  final minimum = minSize * math.min(w, h);

  if (handle == CropHandle.move) {
    final shiftX = moveX.clamp(-left, w - right);
    final shiftY = moveY.clamp(-top, h - bottom);
    return NormalizedRect(
      (left + shiftX) / w,
      (top + shiftY) / h,
      (right + shiftX) / w,
      (bottom + shiftY) / h,
    );
  }

  if (aspect == null) {
    if (handle.movesLeft) {
      left = (left + moveX).clamp(0, math.max(0, right - minimum));
    }
    if (handle.movesRight) {
      right = (right + moveX).clamp(math.min(left + minimum, w), w);
    }
    if (handle.movesTop) {
      top = (top + moveY).clamp(0, math.max(0, bottom - minimum));
    }
    if (handle.movesBottom) {
      bottom = (bottom + moveY).clamp(math.min(top + minimum, h), h);
    }
    return NormalizedRect(left / w, top / h, right / w, bottom / h);
  }

  if (!handle.isCorner) {
    return _dragEdgeKeepingShape(
      left,
      top,
      right,
      bottom,
      handle,
      moveX,
      moveY,
      imageSize: imageSize,
      aspect: aspect,
      minimum: minimum,
    );
  }

  // Corner with a fixed shape: the opposite corner stays put.
  final anchorX = handle.movesLeft ? right : left;
  final anchorY = handle.movesTop ? bottom : top;
  final cornerX = (handle.movesLeft ? left : right) + moveX;
  final cornerY = (handle.movesTop ? top : bottom) + moveY;
  var width = math.max(
    (cornerX - anchorX).abs(),
    (cornerY - anchorY).abs() * aspect,
  );
  var height = width / aspect;
  final maxWidth = handle.movesLeft ? anchorX : w - anchorX;
  final maxHeight = handle.movesTop ? anchorY : h - anchorY;
  if (width > maxWidth) {
    width = maxWidth;
    height = width / aspect;
  }
  if (height > maxHeight) {
    height = maxHeight;
    width = height * aspect;
  }
  if (math.min(width, height) < minimum) {
    final grow = minimum / math.max(math.min(width, height), 1e-9);
    width *= grow;
    height *= grow;
  }
  left = handle.movesLeft ? anchorX - width : anchorX;
  right = handle.movesLeft ? anchorX : anchorX + width;
  top = handle.movesTop ? anchorY - height : anchorY;
  bottom = handle.movesTop ? anchorY : anchorY + height;
  return NormalizedRect(left / w, top / h, right / w, bottom / h);
}

/// An edge drag with a fixed shape (pixel coordinates in, normalised out):
/// the opposite edge stays put and the crossing side is resized about its
/// centre, then slid back inside the image if it pokes out.
NormalizedRect _dragEdgeKeepingShape(
  double left,
  double top,
  double right,
  double bottom,
  CropHandle handle,
  double moveX,
  double moveY, {
  required Size imageSize,
  required double aspect,
  required double minimum,
}) {
  final w = imageSize.width;
  final h = imageSize.height;
  final horizontal = handle == CropHandle.left || handle == CropHandle.right;
  if (horizontal) {
    final anchorX = handle.movesLeft ? right : left;
    final edge = (handle.movesLeft ? left : right) + moveX;
    final maxWidth = math.min(
      handle.movesLeft ? anchorX : w - anchorX,
      h * aspect,
    );
    final minWidth = math.min(math.max(minimum, minimum * aspect), maxWidth);
    final width = (handle.movesLeft ? anchorX - edge : edge - anchorX).clamp(
      minWidth,
      maxWidth,
    );
    final height = width / aspect;
    final newTop = ((top + bottom) / 2 - height / 2).clamp(0.0, h - height);
    left = handle.movesLeft ? anchorX - width : anchorX;
    right = handle.movesLeft ? anchorX : anchorX + width;
    return NormalizedRect(
      left / w,
      newTop / h,
      right / w,
      (newTop + height) / h,
    );
  }
  final anchorY = handle.movesTop ? bottom : top;
  final edge = (handle.movesTop ? top : bottom) + moveY;
  final maxHeight = math.min(
    handle.movesTop ? anchorY : h - anchorY,
    w / aspect,
  );
  final minHeight = math.min(math.max(minimum, minimum / aspect), maxHeight);
  final height = (handle.movesTop ? anchorY - edge : edge - anchorY).clamp(
    minHeight,
    maxHeight,
  );
  final width = height * aspect;
  final newLeft = ((left + right) / 2 - width / 2).clamp(0.0, w - width);
  top = handle.movesTop ? anchorY - height : anchorY;
  bottom = handle.movesTop ? anchorY : anchorY + height;
  return NormalizedRect(
    newLeft / w,
    top / h,
    (newLeft + width) / w,
    bottom / h,
  );
}

/// A new crop dragged out from [anchor] to [point] (both normalised, clamped
/// to the image), as when drawing a selection. With an [aspect] the shape is
/// kept and the rectangle stops at the image edge; it is never smaller than
/// [minSize] of the image's shorter side.
NormalizedRect drawCrop(
  Offset anchor,
  Offset point, {
  required Size imageSize,
  double? aspect,
  double minSize = 0.05,
}) {
  final w = imageSize.width;
  final h = imageSize.height;
  final ax = anchor.dx.clamp(0.0, 1.0) * w;
  final ay = anchor.dy.clamp(0.0, 1.0) * h;
  final px = point.dx.clamp(0.0, 1.0) * w;
  final py = point.dy.clamp(0.0, 1.0) * h;
  final minimum = minSize * math.min(w, h);
  final rightward = px >= ax;
  final downward = py >= ay;

  var width = (px - ax).abs();
  var height = (py - ay).abs();
  if (aspect == null) {
    width = math.max(width, minimum);
    height = math.max(height, minimum);
  } else {
    width = math.max(width, height * aspect);
    height = width / aspect;
    final maxWidth = rightward ? w - ax : ax;
    final maxHeight = downward ? h - ay : ay;
    if (width > maxWidth) {
      width = maxWidth;
      height = width / aspect;
    }
    if (height > maxHeight) {
      height = maxHeight;
      width = height * aspect;
    }
    if (math.min(width, height) < minimum) {
      width = aspect >= 1 ? minimum * aspect : minimum;
      height = width / aspect;
    }
  }
  width = math.min(width, w);
  height = math.min(height, h);
  final left = (rightward ? ax : ax - width).clamp(0.0, w - width);
  final top = (downward ? ay : ay - height).clamp(0.0, h - height);
  return NormalizedRect(
    left / w,
    top / h,
    (left + width) / w,
    (top + height) / h,
  );
}
