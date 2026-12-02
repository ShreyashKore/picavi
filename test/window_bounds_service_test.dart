import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/core/services/window_bounds_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const mainDisplay = Rect.fromLTWH(0, 25, 1512, 920);
  const rightDisplay = Rect.fromLTWH(1512, 0, 2560, 1415);

  group('WindowBoundsService.fitToDisplays', () {
    test('keeps bounds that fit on a display', () {
      const saved = Rect.fromLTWH(100, 100, 1000, 700);
      expect(WindowBoundsService.fitToDisplays(saved, [mainDisplay]), saved);
    });

    test('restores onto the display the window was mostly on', () {
      const saved = Rect.fromLTWH(1800, 200, 1200, 800);
      expect(
        WindowBoundsService.fitToDisplays(saved, [mainDisplay, rightDisplay]),
        saved,
      );
    });

    test('returns null when the display is gone', () {
      const saved = Rect.fromLTWH(1800, 200, 1200, 800);
      expect(WindowBoundsService.fitToDisplays(saved, [mainDisplay]), isNull);
    });

    test('shrinks and moves bounds that overhang the display', () {
      const saved = Rect.fromLTWH(-200, 0, 2000, 1200);
      expect(
        WindowBoundsService.fitToDisplays(saved, [mainDisplay]),
        mainDisplay,
      );
    });

    test('ignores bounds that are too small', () {
      const saved = Rect.fromLTWH(100, 100, 100, 80);
      expect(WindowBoundsService.fitToDisplays(saved, [mainDisplay]), isNull);
    });
  });

  group('WindowBoundsService persistence', () {
    test('round-trips saved bounds', () async {
      SharedPreferences.setMockInitialValues({});
      final service = WindowBoundsService();
      const bounds = Rect.fromLTWH(12, 34, 1024, 768);

      await service.saveBounds(bounds);

      expect(await service.loadBounds(), bounds);
    });

    test('returns null when nothing or garbage is stored', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await WindowBoundsService().loadBounds(), isNull);

      SharedPreferences.setMockInitialValues({
        'windowBounds': ['a', 'b', 'c', 'd'],
      });
      expect(await WindowBoundsService().loadBounds(), isNull);
    });
  });
}
