import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// An edge or corner of a rectangle being resized.
enum FrameEdge {
  topLeft,
  top,
  topRight,
  right,
  bottomRight,
  bottom,
  bottomLeft,
  left,
}

/// The cursor for resizing a rectangle by dragging [edge].
///
/// Flutter's macOS embedder has no diagonal resize cursors (corners would show
/// the arrow), so on macOS this asks the native side for AppKit's frame-resize
/// cursors (macOS 15+), falling back to the closest system cursor. Elsewhere it
/// is the matching system cursor.
MouseCursor frameResizeCursor(FrameEdge edge) {
  if (!kIsWeb && Platform.isMacOS) {
    return _NativeFrameResizeCursor(edge);
  }
  return _systemCursor(edge);
}

SystemMouseCursor _systemCursor(FrameEdge edge) => switch (edge) {
  FrameEdge.topLeft ||
  FrameEdge.bottomRight => SystemMouseCursors.resizeUpLeftDownRight,
  FrameEdge.topRight ||
  FrameEdge.bottomLeft => SystemMouseCursors.resizeUpRightDownLeft,
  FrameEdge.top || FrameEdge.bottom => SystemMouseCursors.resizeUpDown,
  FrameEdge.left || FrameEdge.right => SystemMouseCursors.resizeLeftRight,
};

/// What macOS shows when the native cursors are unavailable: its engine maps
/// the straight resize cursors but not the diagonal ones.
SystemMouseCursor _macFallback(FrameEdge edge) => switch (edge) {
  FrameEdge.top || FrameEdge.bottom => SystemMouseCursors.resizeUpDown,
  FrameEdge.left || FrameEdge.right => SystemMouseCursors.resizeLeftRight,
  _ => SystemMouseCursors.precise,
};

@immutable
class _NativeFrameResizeCursor extends MouseCursor {
  const _NativeFrameResizeCursor(this.edge);

  final FrameEdge edge;

  // Same channel as NativeFileChannelService; see MainFlutterWindow.swift.
  static const MethodChannel _channel = MethodChannel(
    'com.gyanoba.oiv/file_open',
  );

  /// Null until the first attempt, then whether the native side can do it.
  static bool? _nativeAvailable;

  @override
  MouseCursorSession createSession(int device) =>
      _NativeFrameResizeCursorSession(this, device);

  @override
  String get debugDescription => 'FrameResizeCursor(${edge.name})';

  @override
  bool operator ==(Object other) =>
      other is _NativeFrameResizeCursor && other.edge == edge;

  @override
  int get hashCode => edge.hashCode;
}

class _NativeFrameResizeCursorSession extends MouseCursorSession {
  _NativeFrameResizeCursorSession(
    _NativeFrameResizeCursor super.cursor,
    super.device,
  );

  bool _disposed = false;

  FrameEdge get _edge => (cursor as _NativeFrameResizeCursor).edge;

  @override
  Future<void> activate() async {
    if (_NativeFrameResizeCursor._nativeAvailable != false) {
      var shown = false;
      try {
        shown =
            await _NativeFrameResizeCursor._channel.invokeMethod<bool>(
              'setFrameResizeCursor',
              <String, Object>{'edge': _edge.name},
            ) ??
            false;
      } on MissingPluginException {
        shown = false;
      } on PlatformException catch (error) {
        debugPrint('Native resize cursor failed: $error');
        shown = false;
      }
      _NativeFrameResizeCursor._nativeAvailable = shown;
      if (shown || _disposed) {
        return;
      }
    }
    // Mirrors what SystemMouseCursor's own session sends.
    await SystemChannels.mouseCursor.invokeMethod<void>(
      'activateSystemCursor',
      <String, Object>{'device': device, 'kind': _macFallback(_edge).kind},
    );
  }

  @override
  void dispose() {
    _disposed = true;
  }
}
