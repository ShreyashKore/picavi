import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/core/services/app_preferences_service.dart';
import 'package:oiv/core/services/default_viewer_service.dart';
import 'package:oiv/l10n/generated/app_localizations.dart';
import 'package:oiv/library/domain/services/thumbnail_cache_store.dart';
import 'package:oiv/viewer/data/services/slideshow_settings_store.dart';
import 'package:oiv/viewer/presentation/screens/settings_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeStore implements ThumbnailCacheStore {
  _FakeStore(this.bytes, {this.canClear = true});

  int? bytes;
  final bool canClear;
  int clears = 0;
  Completer<void>? measuring;

  @override
  Future<int?> sizeInBytes() async {
    await measuring?.future;
    return bytes;
  }

  @override
  Future<bool> clear() async {
    clears += 1;
    if (canClear) {
      bytes = 0;
    }
    return canClear;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PackageInfo.setMockInitialValues(
      appName: 'Picasa++',
      packageName: 'com.gyanoba.oiv',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  Future<void> pump(
    WidgetTester tester,
    ThumbnailCacheStore? store, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final preferences = AppPreferencesService();
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingsScreen(
          appPreferencesService: preferences,
          defaultViewerService: DefaultViewerService(),
          slideshowSettingsStore: SlideshowSettingsStore(preferences),
          initialStatus: const DefaultViewerStatus.unsupported(),
          thumbnailCacheStore: store,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final clearButton = find.widgetWithText(FilledButton, 'Clear…');
  bool canClear(WidgetTester tester) =>
      tester.widget<FilledButton>(clearButton).enabled;

  testWidgets('shows the size of the thumbnail cache once measured', (
    tester,
  ) async {
    final store = _FakeStore(13002342)..measuring = Completer();
    await pump(tester, store);
    expect(find.text('Calculating size…'), findsOneWidget);
    expect(canClear(tester), isFalse);

    store.measuring!.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('12.4 MB on disk'), findsOneWidget);
    expect(canClear(tester), isTrue);
  });

  testWidgets('formats the size for the locale', (tester) async {
    // The test font is much wider than real ones; long labels need this.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pump(tester, _FakeStore(13002342), locale: const Locale('es'));
    expect(find.textContaining('12,4 MB'), findsOneWidget);
  });

  testWidgets('rounds up to the next unit', (tester) async {
    await pump(tester, _FakeStore(1048570));
    expect(find.textContaining('1 MB on disk'), findsOneWidget);
  });

  testWidgets('an empty or unreadable cache has nothing to clear', (
    tester,
  ) async {
    await pump(tester, _FakeStore(0));
    expect(find.text('No thumbnails stored'), findsOneWidget);
    expect(canClear(tester), isFalse);

    await tester.pumpWidget(const SizedBox());
    await pump(tester, _FakeStore(null));
    expect(find.text('No thumbnails stored'), findsNothing);
    expect(canClear(tester), isFalse);
  });

  testWidgets('cancelling the warning keeps the cache', (tester) async {
    final store = _FakeStore(5120);
    await pump(tester, store);

    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('will be regenerated'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(store.clears, 0);
    expect(find.textContaining('5 KB on disk'), findsOneWidget);
  });

  testWidgets('confirming clears the cache and updates the size', (
    tester,
  ) async {
    final store = _FakeStore(5120);
    await pump(tester, store);

    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await tester.pumpAndSettle();

    expect(store.clears, 1);
    expect(find.text('No thumbnails stored'), findsOneWidget);
    expect(find.text('Thumbnail cache cleared'), findsOneWidget);
    expect(canClear(tester), isFalse);
  });

  testWidgets('says so when the cache could not be cleared', (tester) async {
    await pump(tester, _FakeStore(5120, canClear: false));

    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Clear'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't clear the thumbnail cache"), findsOneWidget);
    expect(find.text('Thumbnail cache cleared'), findsNothing);
    expect(canClear(tester), isTrue);
  });

  testWidgets('has no thumbnail cache row without a store', (tester) async {
    await pump(tester, null);
    expect(find.text('Thumbnail cache'), findsNothing);
    expect(find.text('Version'), findsOneWidget);
  });
}
