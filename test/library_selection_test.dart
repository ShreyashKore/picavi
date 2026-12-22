import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/l10n/generated/app_localizations.dart';
import 'package:oiv/l10n/generated/app_localizations_en.dart';
import 'package:oiv/library/data/library_services.dart';
import 'package:oiv/library/data/services/thumbnail_cache.dart';
import 'package:oiv/library/domain/entities/geo_point.dart';
import 'package:oiv/library/domain/entities/library_query.dart';
import 'package:oiv/library/domain/entities/photo_info.dart';
import 'package:oiv/library/domain/services/library_indexer.dart';
import 'package:oiv/library/presentation/controllers/library_controller.dart';
import 'package:oiv/library/presentation/screens/library_screen.dart';
import 'package:oiv/library/presentation/widgets/library_grid.dart';
import 'package:oiv/library/presentation/widgets/places_map.dart';
import 'package:oiv/viewer/domain/services/file_operations_service.dart';
import 'package:oiv/viewer/presentation/widgets/viewer_actions_menu.dart'
    show revealLabelFor, trashNameFor;

import 'support/editor_fakes.dart';
import 'support/library_fakes.dart';

const String beach = '/pics/goa/beach.jpg';
const String fort = '/pics/goa/fort.jpg';
const String cat = '/pics/home/cat.jpg';

class _RecordingFiles extends TrashOnlyFileOperations {
  final List<String> revealed = [];
  final List<(List<String>, ShareAnchor)> shared = [];

  @override
  Future<bool> reveal(String path) async {
    revealed.add(path);
    return true;
  }

  @override
  bool get canShare => true;

  @override
  Future<bool> share(List<String> paths, ShareAnchor anchor) async {
    shared.add((paths, anchor));
    return true;
  }
}

/// Upserts the photos, then stays open so a test can report more progress.
class _HeldIndexer implements LibraryIndexer {
  _HeldIndexer(this._inner);

  final LibraryIndexer _inner;
  final StreamController<IndexProgress> more = StreamController.broadcast();

  @override
  Stream<IndexProgress> index(List<String> roots) async* {
    yield* _inner.index(roots);
    yield* more.stream;
  }
}

void main() {
  final l10n = AppLocalizationsEn();
  final bin = trashNameFor(l10n);
  late Directory thumbs;
  late LibraryFixture fixture;
  late _RecordingFiles files;
  late InMemoryPhotoInfoRepository info;
  late FakeFaceDetector detector;
  late LibraryIndexer indexer;
  String? opened;

  setUp(() async {
    thumbs = await Directory.systemTemp.createTemp('oiv_sel_thumbs');
    // Newest first in the grid: cat, fort, beach.
    fixture = LibraryFixture(
      [
        catalogPhoto(
          beach,
          taken: DateTime(2019, 7, 14),
          info: const PhotoInfo(location: GeoPoint(15.5, 73.8)),
        ),
        catalogPhoto(fort, taken: DateTime(2020, 1, 2)),
        catalogPhoto(cat, taken: DateTime(2021, 3, 1)),
      ],
      roots: ['/pics'],
    );
    files = _RecordingFiles();
    info = InMemoryPhotoInfoRepository();
    detector = FakeFaceDetector({});
    indexer = fixture.indexer;
    opened = null;
  });

  tearDown(() async {
    await fixture.catalog.close();
    await thumbs.delete(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump();
    }
    // Not pumpAndSettle: thumbnails that are still loading shimmer forever.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openLibrary(
    WidgetTester tester, {
    Size size = const Size(1400, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final services = LibraryServices(
      catalog: fixture.catalog,
      thumbnails: ThumbnailCache(thumbs.path, pixelSource: FakePixelSource()),
      settings: fixture.settings,
      photoInfo: info,
      fileOperations: files,
      indexer: indexer,
      duplicateFinder: fixture.duplicates,
      faceDetector: detector,
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              opened = await Navigator.of(context).push<String>(
                MaterialPageRoute(
                  builder: (_) => LibraryScreen(
                    services: services,
                    pickFolder: () async => '/pics',
                  ),
                ),
              );
            },
            child: const Text('library'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('library'));
    await settle(tester);
  }

  Finder tile(String path) => find.descendant(
    of: find.byType(LibraryGrid),
    matching: find.byKey(ValueKey(path)),
  );

  Set<String> selection(WidgetTester tester) =>
      tester.widget<LibraryGrid>(find.byType(LibraryGrid)).selection;

  Future<void> click(WidgetTester tester, String path) async {
    await tester.tap(tile(path));
    await tester.pump();
  }

  /// Longer than a double-click, in the real time the grid measures.
  Future<void> pause(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 420)),
    );
    await tester.pump(const Duration(milliseconds: 420));
  }

  Future<void> clickWith(
    WidgetTester tester,
    LogicalKeyboardKey key,
    String path,
  ) async {
    await tester.sendKeyDownEvent(key);
    await click(tester, path);
    await tester.sendKeyUpEvent(key);
  }

  Future<void> rightClick(WidgetTester tester, String path) async {
    await tester.tap(tile(path), buttons: kSecondaryButton);
    await settle(tester);
  }

  Finder menuItem(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate((widget) => widget is PopupMenuItem),
  );

  Future<void> choose(WidgetTester tester, String label) async {
    await tester.tap(menuItem(label));
    await settle(tester);
  }

  group('clicks', () {
    testWidgets('a second slow click deselects and closes the bar', (
      tester,
    ) async {
      await openLibrary(tester);
      final gridHeight = tester.getSize(find.byType(LibraryGrid)).height;

      await click(tester, cat);
      expect(find.text('1 selected'), findsOneWidget);
      final withBar = tester.getSize(find.byType(LibraryGrid)).height;
      expect(withBar, lessThan(gridHeight));

      await pause(tester);
      await click(tester, cat);
      expect(selection(tester), isEmpty);
      expect(find.textContaining('selected'), findsNothing);
      expect(find.text('Add to album'), findsNothing);
      // The grid stays put while this may still become a double-click.
      expect(tester.getSize(find.byType(LibraryGrid)).height, withBar);

      await tester.pump(photoDoubleClickTime);
      expect(tester.getSize(find.byType(LibraryGrid)).height, gridHeight);
      expect(opened, isNull);
    });

    testWidgets('clicking one of several narrows to it', (tester) async {
      await openLibrary(tester);
      await click(tester, cat);
      await clickWith(tester, LogicalKeyboardKey.shiftLeft, beach);
      expect(selection(tester), {cat, fort, beach});

      await click(tester, fort);
      expect(selection(tester), {fort});
    });

    testWidgets('Ctrl/Cmd-click toggles, down to nothing', (tester) async {
      await openLibrary(tester);
      await clickWith(tester, LogicalKeyboardKey.controlLeft, cat);
      await clickWith(tester, LogicalKeyboardKey.metaLeft, beach);
      expect(selection(tester), {cat, beach});

      await pause(tester);
      await clickWith(tester, LogicalKeyboardKey.metaLeft, cat);
      expect(selection(tester), {beach});
      await clickWith(tester, LogicalKeyboardKey.controlLeft, beach);
      expect(selection(tester), isEmpty);
      expect(find.textContaining('selected'), findsNothing);
    });

    testWidgets('double-click opens an unselected photo', (tester) async {
      await openLibrary(tester);
      await click(tester, fort);
      await click(tester, fort);
      await settle(tester);
      expect(opened, fort);
    });

    testWidgets('double-click opens the selected photo', (tester) async {
      await openLibrary(tester);
      await click(tester, fort);
      await pause(tester);
      await click(tester, fort);
      await click(tester, fort);
      await settle(tester);
      expect(opened, fort);
    });

    testWidgets('tiles stay under the pointer when scrolled to the end', (
      tester,
    ) async {
      await openLibrary(tester, size: const Size(1400, 420));
      await click(tester, cat);
      await tester.drag(find.byType(LibraryGrid), const Offset(0, -2000));
      await settle(tester);
      await click(tester, beach);
      await pause(tester);

      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(LibraryGrid),
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      expect(position.pixels, greaterThan(0));
      expect(position.pixels, closeTo(position.maxScrollExtent, 0.01));

      final before = tester.getCenter(tile(beach));
      await tester.tapAt(before);
      await tester.pump();
      expect(tester.getCenter(tile(beach)), before);
      await tester.tapAt(before);
      await settle(tester);
      expect(opened, beach);
    });
  });

  test('deselecting forgets where a range starts', () async {
    final controller = LibraryController(
      catalog: fixture.catalog,
      indexer: indexer,
      settings: fixture.settings,
      photoInfo: info,
      fileOperations: files,
      duplicateFinder: fixture.duplicates,
    );
    addTearDown(controller.dispose);
    await controller.open();
    await pumpEventQueue();

    controller
      ..click(cat)
      ..click(cat);
    expect(controller.state.selection, isEmpty);
    expect(controller.state.anchorPath, isNull);

    controller.selectRange(fort);
    expect(controller.state.selection, {fort});
    controller.selectRange(beach);
    expect(controller.state.selection, {fort, beach});

    controller
      ..select(cat)
      ..toggleSelection(cat);
    expect(controller.state.anchorPath, isNull);
  });

  group('context menu', () {
    testWidgets('on an unselected photo selects only it', (tester) async {
      await openLibrary(tester);
      await click(tester, cat);
      await rightClick(tester, beach);

      expect(selection(tester), {beach});
      for (final label in [
        'Open in viewer',
        'Star',
        'Add to album',
        l10n.placesSetLocation,
        l10n.printAction(1),
        l10n.shareAction(1),
        l10n.hideFromLibraryAction(1),
        revealLabelFor(l10n),
        l10n.moveToTrashAction(1, bin),
      ]) {
        expect(menuItem(label), findsOneWidget, reason: label);
      }
      expect(menuItem(l10n.collageButton), findsNothing);
      expect(menuItem(l10n.libraryRemoveFromAlbum), findsNothing);

      // Dismissing it changes nothing else.
      await tester.tapAt(const Offset(5, 5));
      await settle(tester);
      expect(menuItem('Open in viewer'), findsNothing);
      expect(selection(tester), {beach});
      expect(opened, isNull);
    });

    testWidgets('on a selected photo acts on the whole selection', (
      tester,
    ) async {
      await openLibrary(tester);
      await click(tester, cat);
      await clickWith(tester, LogicalKeyboardKey.metaLeft, beach);
      await rightClick(tester, beach);

      expect(selection(tester), {cat, beach});
      expect(menuItem('Open in viewer'), findsNothing);
      expect(menuItem(revealLabelFor(l10n)), findsNothing);
      expect(menuItem(l10n.collageButton), findsOneWidget);

      await choose(tester, 'Star');
      expect(info.stored[cat]?.starred, isTrue);
      expect(info.stored[beach]?.starred, isTrue);
      expect(info.stored[fort], isNull);

      await rightClick(tester, cat);
      await choose(tester, l10n.libraryUnstar);
      expect(info.stored[cat]?.starred ?? false, isFalse);

      await rightClick(tester, cat);
      await choose(tester, l10n.hideFromLibraryAction(2));
      expect(info.stored[beach]?.hidden, isTrue);
      expect(selection(tester), isEmpty);
    });

    testWidgets('opens, reveals and shares', (tester) async {
      await openLibrary(tester);
      await rightClick(tester, fort);
      await choose(tester, revealLabelFor(l10n));
      expect(files.revealed, [fort]);

      final at = tester.getCenter(tile(fort));
      await rightClick(tester, fort);
      await choose(tester, l10n.shareAction(1));
      final (paths, anchor) = files.shared.single;
      expect(paths, [fort]);
      expect(Offset(anchor.left, anchor.top), at);

      await rightClick(tester, fort);
      await choose(tester, 'Open in viewer');
      expect(opened, fort);
    });

    testWidgets('adds to an album and removes from it', (tester) async {
      final album = await tester.runAsync(
        () => fixture.catalog.createAlbum('Trips'),
      );
      Future<List<String>> inAlbum() async => [
        for (final image in (await tester.runAsync(
          () => fixture.catalog.search(LibraryQuery(albumId: album!.id)),
        ))!)
          image.path,
      ];
      await openLibrary(tester);

      await rightClick(tester, cat);
      await choose(tester, 'Add to album');
      await choose(tester, 'Trips');
      expect(await inAlbum(), [cat]);

      await tester.tap(find.text('Trips'));
      await settle(tester);
      await rightClick(tester, cat);
      await choose(tester, l10n.libraryRemoveFromAlbum);
      expect(await inAlbum(), isEmpty);
    });

    testWidgets('makes a new album', (tester) async {
      await openLibrary(tester);
      await rightClick(tester, cat);
      await choose(tester, 'Add to album');
      await choose(tester, 'New album');
      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Pets',
      );
      await tester.pump();
      await tester.tap(find.text('Create'));
      await settle(tester);
      final albums = await tester.runAsync(fixture.catalog.albums);
      expect(albums!.single.imageCount, 1);
    });

    testWidgets('asks before moving to the trash', (tester) async {
      await openLibrary(tester);
      final trash = l10n.moveToTrashAction(1, bin);
      await rightClick(tester, cat);
      await choose(tester, trash);
      expect(find.text(l10n.trashConfirmTitle(1, bin)), findsOneWidget);
      expect(files.trashed, isEmpty);
      await tester.tap(find.text(l10n.cancelLabel));
      await settle(tester);
      expect(files.trashed, isEmpty);
      expect(tile(cat), findsOneWidget);

      await rightClick(tester, cat);
      await choose(tester, trash);
      await tester.tap(find.widgetWithText(FilledButton, trash));
      await settle(tester);
      expect(files.trashed, [cat]);
      expect(tile(cat), findsNothing);
      expect(find.text('1 selected'), findsNothing);
    });

    testWidgets('does nothing if the photo vanished meanwhile', (tester) async {
      final held = _HeldIndexer(fixture.indexer);
      indexer = held;
      await openLibrary(tester);
      await rightClick(tester, cat);

      await tester.runAsync(() => fixture.catalog.remove([cat]));
      held.more.add(const IndexProgress(found: 2, processed: 2, done: true));
      await settle(tester);
      expect(tile(cat), findsNothing);

      await choose(tester, 'Open in viewer');
      expect(opened, isNull);
      expect(find.byType(LibraryScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Control-click opens it on macOS only', (tester) async {
      await openLibrary(tester);
      await clickWith(tester, LogicalKeyboardKey.controlLeft, cat);
      await settle(tester);
      expect(menuItem('Open in viewer'), findsNothing);
      expect(selection(tester), {cat});

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await clickWith(tester, LogicalKeyboardKey.controlLeft, beach);
      await settle(tester);
      debugDefaultTargetPlatformOverride = null;
      expect(menuItem('Open in viewer'), findsOneWidget);
      expect(selection(tester), {beach});
    });
  });

  testWidgets('Places: deselects and has the menu', (tester) async {
    // The map caches its tiles in a folder it asks the system for.
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => thumbs.path);
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await openLibrary(tester);
    await tester.tap(find.text('Places'));
    await settle(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(PlacesMap),
        matching: find.byTooltip(l10n.libraryPhotoCount(1)),
      ),
    );
    await settle(tester);

    await click(tester, beach);
    expect(find.text('1 selected'), findsOneWidget);
    await pause(tester);
    await click(tester, beach);
    expect(find.text('1 selected'), findsNothing);

    await rightClick(tester, beach);
    await choose(tester, 'Star');
    expect(info.stored[beach]?.starred, isTrue);
  });

  testWidgets('People: deselects and offers file actions only', (tester) async {
    detector = FakeFaceDetector({
      cat: [detectedFace(0)],
    });
    await openLibrary(tester);
    await tester.tap(find.text('People').first);
    await settle(tester);
    await tester.tap(find.text('Name…'));
    await settle(tester);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Alice',
    );
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await settle(tester);
    await tester.tap(find.text('Alice'));
    await settle(tester);

    await click(tester, cat);
    expect(selection(tester), {cat});
    await pause(tester);
    await click(tester, cat);
    expect(selection(tester), isEmpty);

    await rightClick(tester, cat);
    expect(selection(tester), {cat});
    expect(menuItem('Open in viewer'), findsOneWidget);
    expect(menuItem('Star'), findsNothing);
    expect(menuItem('Add to album'), findsNothing);
    final trash = l10n.moveToTrashAction(1, bin);
    await choose(tester, trash);
    await tester.tap(find.widgetWithText(FilledButton, trash));
    await settle(tester);
    expect(files.trashed, [cat]);
    expect(tile(cat), findsNothing);
  });
}
