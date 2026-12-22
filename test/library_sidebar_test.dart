import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/core/services/app_preferences_service.dart';
import 'package:oiv/l10n/generated/app_localizations.dart';
import 'package:oiv/library/data/library_services.dart';
import 'package:oiv/library/data/repositories/preferences_library_settings_repository.dart';
import 'package:oiv/library/data/services/thumbnail_cache.dart';
import 'package:oiv/library/domain/entities/catalog_image.dart';
import 'package:oiv/library/presentation/models/folder_tree.dart';
import 'package:oiv/library/presentation/models/library_state.dart';
import 'package:oiv/library/presentation/screens/library_screen.dart';
import 'package:oiv/library/presentation/widgets/library_sidebar.dart';
import 'package:oiv/library/presentation/widgets/sidebar_rows.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/editor_fakes.dart';
import 'support/library_fakes.dart';

const _folders = [
  CatalogFolder(path: '/pics/2019/goa', imageCount: 2),
  CatalogFolder(path: '/pics/2019/goa/raw', imageCount: 3),
  CatalogFolder(path: '/pics/home', imageCount: 1),
];

Widget _app(Widget home, {Locale? locale}) => MaterialApp(
  theme: ThemeData.dark(),
  locale: locale,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

Finder _entry(String label) =>
    find.ancestor(of: find.text(label), matching: find.byType(SidebarEntry));

Finder _inEntry(String label, Finder finder) =>
    find.descendant(of: _entry(label), matching: finder);

Future<void> _rightClick(WidgetTester tester, Finder finder) async {
  await tester.tap(finder, buttons: kSecondaryButton);
  await tester.pumpAndSettle();
}

void main() {
  group('sidebar', () {
    late InMemoryLibrarySettings settings;
    late LibraryState state;
    late List<String> opened;
    late List<Object> actions;
    String? openFolder;

    setUp(() {
      settings = InMemoryLibrarySettings();
      state = LibraryState(
        isLoading: false,
        roots: const ['/pics'],
        folders: _folders,
        albums: const [Album(id: 7, name: 'Pets', imageCount: 4)],
      );
      opened = [];
      actions = [];
      openFolder = null;
    });

    Future<void> pump(
      WidgetTester tester, {
      Size size = const Size(1000, 800),
      Locale? locale,
      Key? key,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          locale: locale,
          Scaffold(
            body: Row(
              children: [
                LibrarySidebar(
                  key: key,
                  state: state,
                  settings: settings,
                  openFolder: openFolder,
                  onAllPhotos: () => opened.add('all'),
                  onStarred: () => opened.add('starred'),
                  onPlaces: () => opened.add('places'),
                  onPeople: () => opened.add('people'),
                  onFolder: opened.add,
                  onAlbum: (id) => opened.add('album $id'),
                  onAddFolder: () {},
                  onFolderAction: (folder, action) =>
                      actions.add((folder.path, action)),
                  onCreateAlbum: () {},
                  onAlbumAction: (album, action) =>
                      actions.add((album.id, action)),
                ),
                const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    double width(WidgetTester tester) =>
        tester.getSize(find.byType(LibrarySidebar)).width;

    bool located(WidgetTester tester, String label) =>
        tester.widget<SidebarEntry>(_entry(label)).located;

    testWidgets('the chevron collapses without opening; it is remembered', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('raw'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('raw')).dx,
        greaterThan(tester.getTopLeft(find.text('goa')).dx),
      );
      expect(_inEntry('raw', find.byTooltip('Collapse')), findsNothing);

      await tester.tap(_inEntry('goa', find.byTooltip('Collapse')));
      await tester.pumpAndSettle();
      expect(find.text('raw'), findsNothing);
      expect(opened, isEmpty);
      expect(settings.collapsed, {'/pics/2019/goa'});

      // A rescan replaces the folders; what is collapsed stays so.
      state = state.copyWith(
        folders: [
          ..._folders,
          const CatalogFolder(path: '/pics/new', imageCount: 1),
        ],
      );
      await pump(tester);
      expect(find.text('new'), findsOneWidget);
      expect(find.text('raw'), findsNothing);

      // As after a restart.
      await pump(tester, key: UniqueKey());
      expect(find.text('raw'), findsNothing);

      await tester.tap(_inEntry('goa', find.byTooltip('Expand')));
      await tester.pumpAndSettle();
      expect(find.text('raw'), findsOneWidget);
      expect(settings.collapsed, isEmpty);
    });

    testWidgets('collapse all and expand all', (tester) async {
      await pump(tester);
      await tester.tap(find.byTooltip('Collapse all'));
      await tester.pumpAndSettle();
      expect(find.text('/pics'), findsOneWidget);
      expect(find.text('2019'), findsNothing);
      expect(settings.collapsed, {'/pics', '/pics/2019', '/pics/2019/goa'});

      await tester.tap(find.byTooltip('Expand all'));
      await tester.pumpAndSettle();
      expect(find.text('raw'), findsOneWidget);
      expect(settings.collapsed, isEmpty);
    });

    testWidgets('right-click and the "…" button open the same folder menu', (
      tester,
    ) async {
      await pump(tester);
      final at = tester.getCenter(find.text('home'));
      await _rightClick(tester, find.text('home'));
      expect(find.text('Hide folder'), findsOneWidget);
      expect(find.byType(PopupMenuItem<FolderAction>), findsNWidgets(2));
      final menu = tester.getRect(
        find.byType(PopupMenuItem<FolderAction>).first,
      );
      expect(menu.left, closeTo(at.dx, 1));
      expect(menu.top, closeTo(at.dy, 20));
      expect(opened, isEmpty);

      await tester.tap(find.text('Hide folder'));
      await tester.pumpAndSettle();
      expect(actions, [('/pics/home', FolderAction.hide)]);
      expect(opened, isEmpty);

      await tester.tap(_inEntry('/pics', find.byIcon(Icons.more_horiz)));
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<FolderAction>), findsNWidgets(3));
    });

    testWidgets('a rescan while the menu is open keeps the choice', (
      tester,
    ) async {
      await pump(tester);
      await _rightClick(tester, find.text('home'));
      state = state.copyWith(folders: _folders.sublist(0, 1));
      await pump(tester);
      await tester.tap(find.text('Hide folder'));
      await tester.pumpAndSettle();
      expect(actions, [('/pics/home', FolderAction.hide)]);
    });

    testWidgets('Control-click is a right-click on macOS', (tester) async {
      await pump(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.tap(find.text('home'));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<FolderAction>), findsNWidgets(2));
      expect(opened, isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('right-click on an album opens its menu', (tester) async {
      await pump(tester);
      await _rightClick(tester, find.text('Pets'));
      expect(find.byType(PopupMenuItem<AlbumAction>), findsNWidgets(2));
      expect(opened, isEmpty);
      await tester.tap(find.byType(PopupMenuItem<AlbumAction>).last);
      await tester.pumpAndSettle();
      expect(actions, [(7, AlbumAction.delete)]);
    });

    testWidgets(
      'dragging the edge resizes within limits, double-click resets',
      (tester) async {
        await pump(tester);
        final handle = find.byType(SidebarResizeHandle);
        expect(width(tester), LibrarySidebar.defaultWidth);

        await tester.drag(handle, const Offset(60, 0));
        await tester.pumpAndSettle();
        expect(width(tester), 330);
        expect(settings.width, 330);

        await pump(tester, key: UniqueKey());
        expect(width(tester), 330);

        await tester.drag(handle, const Offset(600, 0));
        await tester.pumpAndSettle();
        expect(width(tester), LibrarySidebar.maxWidth);
        await tester.drag(handle, const Offset(-600, 0));
        await tester.pumpAndSettle();
        expect(width(tester), LibrarySidebar.minWidth);
        expect(tester.takeException(), isNull);

        await tester.tap(handle);
        await tester.pump(const Duration(milliseconds: 80));
        await tester.tap(handle);
        await tester.pumpAndSettle();
        expect(width(tester), LibrarySidebar.defaultWidth);
        expect(settings.width, isNull);
      },
    );

    testWidgets('a small window keeps room for the photos', (tester) async {
      settings.width = 500;
      await pump(tester, size: const Size(600, 500));
      expect(width(tester), 600 - LibrarySidebar.minContentWidth);
      // The choice comes back with the room.
      await pump(tester);
      expect(width(tester), 500);
    });

    testWidgets('locate expands, scrolls to and highlights the open folder', (
      tester,
    ) async {
      state = state.copyWith(
        folders: [
          for (var i = 10; i < 60; i++)
            CatalogFolder(path: '/pics/a$i', imageCount: 1),
          const CatalogFolder(path: '/pics/z/deep/er', imageCount: 1),
        ],
      );
      settings.collapsed = {'/pics', '/pics/z', '/pics/z/deep', '/pics/a10'};
      openFolder = '/pics/z/deep/er';
      await pump(tester, size: const Size(1000, 500));
      expect(find.text('er'), findsNothing);

      await tester.tap(find.byTooltip('Show the open folder in the list'));
      await tester.pumpAndSettle();
      expect(located(tester, 'er'), isTrue);
      expect(find.text('er').hitTestable(), findsOneWidget);
      expect(settings.collapsed, {'/pics/a10'});
      expect(opened, isEmpty);

      // The highlight goes when another folder becomes the open one.
      openFolder = '/pics/a59';
      await pump(tester, size: const Size(1000, 500));
      expect(located(tester, 'er'), isFalse);
    });

    testWidgets('locate is disabled for a folder outside the library', (
      tester,
    ) async {
      IconButton button() => tester.widget(
        find.ancestor(
          of: find.byIcon(Icons.my_location),
          matching: find.byType(IconButton),
        ),
      );
      await pump(tester);
      expect(button().onPressed, isNull);
      openFolder = '/elsewhere';
      await pump(tester);
      expect(button().onPressed, isNull);
      openFolder = '/pics/home';
      await pump(tester);
      expect(button().onPressed, isNotNull);
    });

    testWidgets('locate lists a hidden folder while it is highlighted', (
      tester,
    ) async {
      state = state.copyWith(hiddenFolders: {'/pics/2019/goa'});
      openFolder = '/pics/2019/goa';
      await pump(tester);
      expect(find.text('goa'), findsNothing);
      // Its sub-folder isn't hidden, so it stays, under the nearest parent.
      expect(find.text('raw'), findsOneWidget);

      await tester.tap(find.byTooltip('Show the open folder in the list'));
      await tester.pumpAndSettle();
      expect(located(tester, 'goa'), isTrue);
      expect(tester.widget<SidebarEntry>(_entry('goa')).dimmed, isTrue);

      await tester.tap(find.text('home'));
      await tester.pumpAndSettle();
      expect(find.text('goa'), findsNothing);
    });

    testWidgets('arrow keys move, collapse and expand; Enter opens', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.text('goa'));
      await tester.pumpAndSettle();
      expect(opened, ['/pics/2019/goa']);
      opened.clear();

      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      await press(LogicalKeyboardKey.arrowLeft);
      expect(find.text('raw'), findsNothing);
      await press(LogicalKeyboardKey.arrowRight);
      expect(find.text('raw'), findsOneWidget);
      await press(LogicalKeyboardKey.arrowRight);
      await press(LogicalKeyboardKey.enter);
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.enter);
      await press(LogicalKeyboardKey.arrowUp);
      await press(LogicalKeyboardKey.arrowLeft);
      await press(LogicalKeyboardKey.enter);
      expect(opened, ['/pics/2019/goa/raw', '/pics/home', '/pics/2019/goa']);
    });

    testWidgets('mirrors in right-to-left languages', (tester) async {
      await pump(tester, locale: const Locale('ar'));
      final sidebar = tester.getRect(find.byType(LibrarySidebar));
      expect(sidebar.right, 1000);
      expect(
        tester.getRect(find.byType(SidebarResizeHandle)).left,
        sidebar.left,
      );
      // Deeper folders start further left; the menu is at the far left.
      expect(
        tester.getRect(find.text('raw')).right,
        lessThan(tester.getRect(find.text('goa')).right),
      );
      expect(
        tester.getCenter(_inEntry('goa', find.byIcon(Icons.more_horiz))).dx,
        lessThan(tester.getRect(find.text('goa')).left),
      );

      await tester.drag(find.byType(SidebarResizeHandle), const Offset(-50, 0));
      await tester.pumpAndSettle();
      expect(width(tester), 320);

      await tester.tap(find.text('goa'));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('raw'), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('raw'), findsOneWidget);
    });

    testWidgets('long, deep names and large text fit the narrowest sidebar', (
      tester,
    ) async {
      settings.width = LibrarySidebar.minWidth;
      final deep = List.generate(20, (i) => 'folder number $i').join('/');
      state = state.copyWith(
        folders: [CatalogFolder(path: '/pics/$deep', imageCount: 12345)],
      );
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await pump(tester, size: const Size(480, 3000));
      expect(tester.takeException(), isNull);
      expect(
        _inEntry(
          'folder number 19',
          find.byIcon(Icons.more_horiz),
        ).hitTestable(),
        findsOneWidget,
      );
    });
  });

  test('folders that differ only in case keep their own sub-folders', () {
    final tree = nestFolders(
      buildFolderTree(
        ['/pics'],
        const [
          CatalogFolder(path: '/pics/A/x', imageCount: 1),
          CatalogFolder(path: '/pics/a/y', imageCount: 1),
        ],
        const {},
      ),
    );
    expect(
      [
        for (final branch in tree.single.children)
          (branch.folder.name, branch.children.single.folder.name),
      ],
      [('A', 'x'), ('a', 'y')],
    );
  });

  test('sidebar preferences round-trip', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final settings = PreferencesLibrarySettingsRepository(
      AppPreferencesService(),
    );
    expect(await settings.sidebarWidth(), isNull);
    expect(await settings.collapsedFolders(), isEmpty);
    await settings.setSidebarWidth(312.5);
    await settings.setCollapsedFolders({'/b', '/a'});
    expect(await settings.sidebarWidth(), 312.5);
    expect(await settings.collapsedFolders(), {'/a', '/b'});
    await settings.setSidebarWidth(null);
    expect(await settings.sidebarWidth(), isNull);

    SharedPreferences.setMockInitialValues({'librarySidebarWidth': 'wide'});
    expect(await settings.sidebarWidth(), isNull);
  });

  group('in the library screen', () {
    late Directory thumbs;
    late LibraryFixture fixture;
    String? result;

    setUp(() async {
      result = null;
      thumbs = await Directory.systemTemp.createTemp('oiv_sidebar_thumbs');
      fixture = LibraryFixture(
        [
          catalogPhoto('/pics/goa/beach.jpg', taken: DateTime(2019, 7, 14)),
          catalogPhoto('/pics/home/cat.jpg', taken: DateTime(2021, 3, 1)),
        ],
        roots: ['/pics'],
      );
    });

    tearDown(() async {
      await fixture.catalog.close();
      await thumbs.delete(recursive: true);
    });

    // Not pumpAndSettle: thumbnails that are still loading shimmer forever.
    Future<void> pumpFrames(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 4; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 30)),
        );
        await tester.pump();
      }
      await pumpFrames(tester);
    }

    Future<void> open(WidgetTester tester, {String? openImagePath}) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final services = LibraryServices(
        catalog: fixture.catalog,
        thumbnails: ThumbnailCache(thumbs.path, pixelSource: FakePixelSource()),
        settings: fixture.settings,
        photoInfo: InMemoryPhotoInfoRepository(),
        fileOperations: fixture.files,
        indexer: fixture.indexer,
        duplicateFinder: fixture.duplicates,
        faceDetector: FakeFaceDetector({}),
      );
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<String>(
                  MaterialPageRoute(
                    builder: (_) => LibraryScreen(
                      services: services,
                      pickFolder: () async => null,
                      openImagePath: openImagePath,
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

    Future<void> locate(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Show the open folder in the list'));
      await pumpFrames(tester);
    }

    bool located(WidgetTester tester, String label) =>
        tester.widget<SidebarEntry>(_entry(label)).located;

    testWidgets('locates the selected photo, else the viewer\'s image', (
      tester,
    ) async {
      await open(tester, openImagePath: '/pics/goa/beach.jpg');
      await locate(tester);
      expect(located(tester, 'goa'), isTrue);

      await tester.tap(find.bySemanticsLabel('cat.jpg'));
      await pumpFrames(tester);
      expect(located(tester, 'goa'), isFalse);
      await locate(tester);
      expect(located(tester, 'home'), isTrue);
    });

    testWidgets('Enter opens the photo picked after using the outline', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text('All photos'));
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.tap(find.bySemanticsLabel('cat.jpg'));
      await pumpFrames(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(tester);
      expect(result, '/pics/home/cat.jpg');
    });

    testWidgets('Escape still works from the outline', (tester) async {
      await open(tester);
      await tester.tap(find.text('goa'));
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(find.byType(LibraryScreen), findsNothing);
    });
  });
}
