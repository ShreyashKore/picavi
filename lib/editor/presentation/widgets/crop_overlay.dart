import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../core/cursors/frame_resize_cursor.dart';
import '../../domain/entities/edit_operation.dart';
import '../models/crop_geometry.dart';

/// The image with a crop rectangle on top: everything outside the crop is
/// darkened, the crop can be moved, resized from any corner or edge, or
/// redrawn by dragging out a new one outside it.
///
/// Fills its parent; [imageRect] says where the image sits, so the handles
/// can reach past the image's edges and the cursor stays right while a drag
/// wanders off the image.
class CropOverlay extends StatefulWidget {
  const CropOverlay({
    super.key,
    required this.imageRect,
    required this.rect,
    required this.imageSize,
    required this.onChanged,
    required this.child,
    this.aspect,
  });

  /// Where the image is drawn, in this widget's coordinates.
  final Rect imageRect;

  /// The crop, normalised to the image.
  final NormalizedRect rect;

  /// Pixel size of the image being cropped, for aspect-ratio maths.
  final Size imageSize;

  /// Width ÷ height to keep, or null for a free crop.
  final double? aspect;
  final ValueChanged<NormalizedRect> onChanged;

  /// The image, laid out in [imageRect].
  final Widget child;

  /// How far a handle's hit area reaches outside the crop rectangle.
  static const double handleReach = 14;

  @override
  State<CropOverlay> createState() => _CropOverlayState();
}

class _CropOverlayState extends State<CropOverlay> {
  /// How far a handle's hit area reaches into the crop rectangle, at most.
  static const double _handleInset = 14;

  static final bool _isMacOS = !kIsWeb && Platform.isMacOS;

  NormalizedRect? _dragStart;
  Offset _dragDelta = Offset.zero;
  CropHandle? _active;
  CropHandle? _hovered;
  Offset? _drawAnchor;

  bool get _interacting => _active != null || _drawAnchor != null;

  Offset _normalise(Offset local) {
    final image = widget.imageRect;
    return Offset(
      (local.dx - image.left) / image.width,
      (local.dy - image.top) / image.height,
    );
  }

  void _startDrag(CropHandle handle) {
    setState(() {
      _active = handle;
      _dragStart = widget.rect;
      _dragDelta = Offset.zero;
    });
  }

  void _updateDrag(DragUpdateDetails details) {
    final start = _dragStart;
    final handle = _active;
    if (start == null || handle == null) {
      return;
    }
    _dragDelta += details.delta;
    widget.onChanged(
      dragCrop(
        start,
        handle,
        _dragDelta.dx / widget.imageRect.width,
        _dragDelta.dy / widget.imageRect.height,
        imageSize: widget.imageSize,
        aspect: widget.aspect,
      ),
    );
  }

  void _startDraw(DragStartDetails details) {
    setState(() => _drawAnchor = _normalise(details.localPosition));
  }

  void _updateDraw(DragUpdateDetails details) {
    final anchor = _drawAnchor;
    if (anchor == null) {
      return;
    }
    widget.onChanged(
      drawCrop(
        anchor,
        _normalise(details.localPosition),
        imageSize: widget.imageSize,
        aspect: widget.aspect,
      ),
    );
  }

  void _endInteraction() {
    setState(() {
      _active = null;
      _dragStart = null;
      _drawAnchor = null;
    });
  }

  MouseCursor _cursorFor(CropHandle handle, {bool dragging = false}) {
    return switch (handle) {
      CropHandle.move =>
        _isMacOS
            ? (dragging ? SystemMouseCursors.grabbing : SystemMouseCursors.grab)
            : SystemMouseCursors.move,
      CropHandle.topLeft => frameResizeCursor(FrameEdge.topLeft),
      CropHandle.top => frameResizeCursor(FrameEdge.top),
      CropHandle.topRight => frameResizeCursor(FrameEdge.topRight),
      CropHandle.right => frameResizeCursor(FrameEdge.right),
      CropHandle.bottomRight => frameResizeCursor(FrameEdge.bottomRight),
      CropHandle.bottom => frameResizeCursor(FrameEdge.bottom),
      CropHandle.bottomLeft => frameResizeCursor(FrameEdge.bottomLeft),
      CropHandle.left => frameResizeCursor(FrameEdge.left),
    };
  }

  /// The hit area for [handle]: corners are squares straddling the corner,
  /// edges are strips along the whole side (corners sit on top of them).
  static Rect _hitArea(CropHandle handle, Rect rect) {
    const out = CropOverlay.handleReach;
    final inset = math.min(_handleInset, rect.shortestSide / 4);
    return switch (handle) {
      CropHandle.move => rect,
      CropHandle.topLeft => Rect.fromLTRB(
        rect.left - out,
        rect.top - out,
        rect.left + inset,
        rect.top + inset,
      ),
      CropHandle.topRight => Rect.fromLTRB(
        rect.right - inset,
        rect.top - out,
        rect.right + out,
        rect.top + inset,
      ),
      CropHandle.bottomRight => Rect.fromLTRB(
        rect.right - inset,
        rect.bottom - inset,
        rect.right + out,
        rect.bottom + out,
      ),
      CropHandle.bottomLeft => Rect.fromLTRB(
        rect.left - out,
        rect.bottom - inset,
        rect.left + inset,
        rect.bottom + out,
      ),
      CropHandle.top => Rect.fromLTRB(
        rect.left,
        rect.top - out,
        rect.right,
        rect.top + inset,
      ),
      CropHandle.bottom => Rect.fromLTRB(
        rect.left,
        rect.bottom - inset,
        rect.right,
        rect.bottom + out,
      ),
      CropHandle.left => Rect.fromLTRB(
        rect.left - out,
        rect.top,
        rect.left + inset,
        rect.bottom,
      ),
      CropHandle.right => Rect.fromLTRB(
        rect.right - inset,
        rect.top,
        rect.right + out,
        rect.bottom,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.imageRect;
    final crop = widget.rect;
    final rect = Rect.fromLTRB(
      image.left + crop.left * image.width,
      image.top + crop.top * image.height,
      image.left + crop.right * image.width,
      image.top + crop.bottom * image.height,
    );
    const edges = [
      CropHandle.top,
      CropHandle.right,
      CropHandle.bottom,
      CropHandle.left,
    ];
    const corners = [
      CropHandle.topLeft,
      CropHandle.topRight,
      CropHandle.bottomRight,
      CropHandle.bottomLeft,
    ];

    Widget dragArea(CropHandle handle) {
      return Positioned.fromRect(
        key: ValueKey(handle),
        rect: _hitArea(handle, rect),
        child: MouseRegion(
          cursor: _cursorFor(handle),
          onEnter: (_) => setState(() => _hovered = handle),
          onExit: (_) {
            if (_hovered == handle) {
              setState(() => _hovered = null);
            }
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (_) => _startDrag(handle),
            onPanUpdate: _updateDrag,
            onPanEnd: (_) => _endInteraction(),
            onPanCancel: _endInteraction,
          ),
        ),
      );
    }

    final activeCursor = _drawAnchor != null
        ? SystemMouseCursors.precise
        : _active == null
        ? null
        : _cursorFor(_active!, dragging: true);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fromRect(rect: image, child: widget.child),
        // Dragging anywhere outside the crop draws a new one.
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('crop-draw-area'),
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onPanStart: _startDraw,
            onPanUpdate: _updateDraw,
            onPanEnd: (_) => _endInteraction(),
            onPanCancel: _endInteraction,
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: image,
                  child: const MouseRegion(cursor: SystemMouseCursors.precise),
                ),
              ],
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _CropPainter(
                image: image,
                crop: rect,
                highlighted: _active ?? (_drawAnchor == null ? _hovered : null),
                accent: Theme.of(context).colorScheme.primary,
                interacting: _interacting,
              ),
            ),
          ),
        ),
        dragArea(CropHandle.move),
        for (final handle in edges) dragArea(handle),
        for (final handle in corners) dragArea(handle),
        // Keeps the drag's cursor while the pointer strays off its handle.
        if (activeCursor != null)
          Positioned.fill(child: MouseRegion(cursor: activeCursor)),
      ],
    );
  }
}

class _CropPainter extends CustomPainter {
  const _CropPainter({
    required this.image,
    required this.crop,
    required this.highlighted,
    required this.accent,
    required this.interacting,
  });

  final Rect image;
  final Rect crop;
  final CropHandle? highlighted;
  final Color accent;
  final bool interacting;

  static const double _thickness = 3.5;

  @override
  void paint(Canvas canvas, Size size) {
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(image)
      ..addRect(crop);
    canvas.drawPath(outside, Paint()..color = const Color(0xA6000000));

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: interacting ? 0.55 : 0.28)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = crop.left + crop.width * i / 3;
      final y = crop.top + crop.height * i / 3;
      canvas.drawLine(Offset(x, crop.top), Offset(x, crop.bottom), grid);
      canvas.drawLine(Offset(crop.left, y), Offset(crop.right, y), grid);
    }
    canvas.drawRect(
      crop,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    for (final handle in CropHandle.values) {
      if (handle == CropHandle.move) {
        continue;
      }
      final path = _handlePath(handle);
      // A soft dark halo keeps white handles visible on bright photos.
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _thickness + 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = handle == highlighted ? accent : Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = handle == highlighted ? _thickness + 1 : _thickness
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  /// Corner brackets and mid-edge bars, sized down for small crops.
  Path _handlePath(CropHandle handle) {
    final corner = math.min(18.0, crop.shortestSide / 3);
    final bar = math.min(26.0, crop.shortestSide / 3);
    final path = Path();
    void bracket(Offset point, double dx, double dy) {
      path
        ..moveTo(point.dx + corner * dx, point.dy)
        ..lineTo(point.dx, point.dy)
        ..lineTo(point.dx, point.dy + corner * dy);
    }

    void line(Offset a, Offset b) => path
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy);

    switch (handle) {
      case CropHandle.topLeft:
        bracket(crop.topLeft, 1, 1);
      case CropHandle.topRight:
        bracket(crop.topRight, -1, 1);
      case CropHandle.bottomRight:
        bracket(crop.bottomRight, -1, -1);
      case CropHandle.bottomLeft:
        bracket(crop.bottomLeft, 1, -1);
      case CropHandle.top:
        line(
          crop.topCenter.translate(-bar / 2, 0),
          crop.topCenter.translate(bar / 2, 0),
        );
      case CropHandle.bottom:
        line(
          crop.bottomCenter.translate(-bar / 2, 0),
          crop.bottomCenter.translate(bar / 2, 0),
        );
      case CropHandle.left:
        line(
          crop.centerLeft.translate(0, -bar / 2),
          crop.centerLeft.translate(0, bar / 2),
        );
      case CropHandle.right:
        line(
          crop.centerRight.translate(0, -bar / 2),
          crop.centerRight.translate(0, bar / 2),
        );
      case CropHandle.move:
        break;
    }
    return path;
  }

  @override
  bool shouldRepaint(_CropPainter oldDelegate) =>
      oldDelegate.image != image ||
      oldDelegate.crop != crop ||
      oldDelegate.highlighted != highlighted ||
      oldDelegate.accent != accent ||
      oldDelegate.interacting != interacting;
}
