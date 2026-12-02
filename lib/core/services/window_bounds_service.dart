import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

/// Remembers the main window's size and position between launches.
class WindowBoundsService {
  static const String _boundsKey = 'windowBounds';

  /// Smallest window we will restore; anything smaller is treated as invalid.
  static const Size minimumSize = Size(480, 360);

  Future<Rect?> loadBounds() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final values = preferences.getStringList(_boundsKey);
      if (values == null || values.length != 4) {
        return null;
      }
      final numbers = values.map(double.tryParse).toList();
      if (numbers.any((value) => value == null || !value.isFinite)) {
        return null;
      }
      return Rect.fromLTWH(numbers[0]!, numbers[1]!, numbers[2]!, numbers[3]!);
    } catch (error) {
      debugPrint('Could not load window bounds: $error');
      return null;
    }
  }

  Future<void> saveBounds(Rect bounds) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setStringList(_boundsKey, [
        bounds.left.toString(),
        bounds.top.toString(),
        bounds.width.toString(),
        bounds.height.toString(),
      ]);
    } catch (error) {
      debugPrint('Could not save window bounds: $error');
    }
  }

  /// Returns [saved] fitted to the display it is mostly on, or null when it is
  /// too small or no longer on any display (e.g. a monitor was unplugged), so
  /// the window never opens off-screen.
  static Rect? fitToDisplays(Rect saved, List<Rect> visibleAreas) {
    if (saved.width < minimumSize.width || saved.height < minimumSize.height) {
      return null;
    }

    Rect? bestArea;
    var bestOverlap = 0.0;
    for (final area in visibleAreas) {
      final overlap = saved.intersect(area);
      if (overlap.width <= 0 || overlap.height <= 0) {
        continue;
      }
      final overlapArea = overlap.width * overlap.height;
      if (overlapArea > bestOverlap) {
        bestOverlap = overlapArea;
        bestArea = area;
      }
    }
    if (bestArea == null) {
      return null;
    }

    final width = saved.width.clamp(minimumSize.width, bestArea.width);
    final height = saved.height.clamp(minimumSize.height, bestArea.height);
    final left = saved.left.clamp(bestArea.left, bestArea.right - width);
    final top = saved.top.clamp(bestArea.top, bestArea.bottom - height);
    return Rect.fromLTWH(left, top, width, height);
  }
}

/// Saves the window bounds whenever the user moves or resizes the window.
/// Full-screen and minimized states are skipped so the normal frame is kept.
class WindowBoundsPersister with WindowListener {
  WindowBoundsPersister(this._service);

  final WindowBoundsService _service;
  Timer? _debounce;

  void attach() => windowManager.addListener(this);

  @override
  void onWindowResized() => _scheduleSave();

  @override
  void onWindowMoved() => _scheduleSave();

  @override
  void onWindowResize() => _scheduleSave();

  @override
  void onWindowMove() => _scheduleSave();

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      unawaited(_save());
    });
  }

  Future<void> _save() async {
    try {
      if (await windowManager.isFullScreen() ||
          await windowManager.isMinimized()) {
        return;
      }
      await _service.saveBounds(await windowManager.getBounds());
    } catch (error) {
      debugPrint('Could not read window bounds: $error');
    }
  }
}
