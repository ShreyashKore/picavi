# AGENTS.md

Cross-tool agent guidance for this repository (the open `AGENTS.md` standard).
Claude Code reads [CLAUDE.md](CLAUDE.md), which mirrors this file — **keep both in sync.**

## What this is

**Picasa++** (code name `oiv`, "Open Image Viewer") is a Flutter **desktop** image
viewer (macOS, Linux, Windows — no mobile/web). Opening one image loads every
supported sibling in the same folder into a Picasa-style gallery with a bottom
thumbnail rail, zoom/pan, keyboard navigation, and slideshow.

- Entry point: `lib/main.dart` → `lib/app.dart` → `ViewerScreen`.
- Dart import package: `package:oiv/...`. Bundle id / channel namespace: `com.gyanoba.oiv`.
- Dart SDK `^3.11.5`; lints via `package:flutter_lints` (`analysis_options.yaml`).

**Naming:** the app shows itself as **Picasa++** — app bundle, window titles,
installer names and UI text. The project itself is still **Picavi**: README, website,
roadmap, releases and their file names, repository and URLs. `oiv` is the internal code
name — Dart package, bundle id, method channel, Linux/Windows binary and the Windows
`ProductName`. Keep the split: the bundle id, Linux application id and Windows
`ProductName` decide where users' data is stored, so renaming them would lose settings
and albums. Never rename the `.picavi.json` sidecars (they hold users' edits), the
Windows ProgID `Picavi.ImageFile` or the `picavi` deb package either.

## Commands

```bash
flutter pub get                       # install deps
flutter run -d macos                  # run (also -d linux / -d windows)
flutter run -d macos --dart-entrypoint-args=/path/img.jpg  # run with an image path argument
flutter analyze                       # static analysis — must pass clean
flutter test                          # run all tests
flutter test test/viewer_controller_test.dart   # single test file
flutter gen-l10n                      # regenerate localizations after editing .arb
```

Run `flutter analyze` and `flutter test` before considering a change done.

## Architecture

Feature-first, layered (Clean-Architecture-lite). Dependency direction:
**presentation → domain ← data**. Domain is pure Dart and imports neither.

```
lib/
  main.dart          window setup (window_manager + screen_retriever), arg/startup-path resolution
  app.dart           MaterialApp, dark theme, localization delegates
  core/              cross-feature: services/ (AppPreferencesService, DefaultViewerService),
                     theme/, widgets/ (AppImage), images/ (SystemDecodedImage),
                     l10n/ (context.l10n extension)
  l10n/              .arb sources + generated/ (do NOT hand-edit generated/)
  viewer/            viewer feature module
    domain/          entities, repository/service interfaces (ImageRepository, ImagePickerService,
                     FileOperationsService, ImageTransformService), image extension constants
    data/            FileSystemImageRepository, DesktopImagePickerService, DesktopFileOperationsService,
                     RasterImageTransformService, SlideshowSettingsStore, NativeFileChannelService
    presentation/    controllers/ (ViewerController), models/ (ViewerState, ViewerNotice),
                     screens/, widgets/
  editor/            non-destructive editor feature module
    domain/          EditOperation (sealed: crop, rotate, straighten, levels, tune, effect,
                     red-eye), ImageEdits, RgbaImage, ExportOptions; interfaces
                     ImageEditRepository, ImagePixelSource, EditRenderService,
                     ImageExportService, QuickFixService
    data/            pipeline/edit_pipeline.dart (pure-Dart pixel ops shared by preview and
                     export), SidecarImageEditRepository (.picavi.json), FlutterImagePixelSource,
                     IsolateEditRenderService, EditedImageProvider, RasterImageExportService,
                     RenderingQuickFixService
    presentation/    EditorController + EditorState, EditorScreen, crop overlay, side panel,
                     export options dialog
  library/           photo library feature module (opt-in watched folders)
    domain/          PhotoInfo (star/caption/tags/hidden), CatalogImage, LibraryQuery, Album;
                     CatalogRepository, PhotoInfoRepository, LibrarySettingsRepository,
                     LibraryIndexer, DuplicateFinder
    data/            SqliteCatalogRepository (sqlite3), FileSystemLibraryIndexer (isolates),
                     ThumbnailCache + CachedThumbnailImage, HashingDuplicateFinder,
                     SidecarPhotoInfoRepository, LibraryServices (opens it all)
    presentation/    LibraryController + LibraryState, LibraryScreen, DuplicatesScreen,
                     sidebar (one two_dimensional_scrollables TreeView), grid, folder tree,
                     library_photo_menu.dart (actions shared by selection bar + context menu)
  collage/           collage + contact sheet maker: CollageOptions/CollageService (domain),
                     collage_renderer.dart (pure-Dart layouts) + RasterCollageService (data),
                     options dialog (presentation)
  print_photos/      printing: PrintLayout, print_pdf.dart (PDF via package:pdf), print_flow.dart
                     (layout dialog → system print dialog via package:printing)
```

- **State:** plain `ChangeNotifier` + immutable `ViewerState`; no state-management
  package. Mutate only via `ViewerState.copyWith` + `notifyListeners()`.
- **DI:** manual constructor injection of `domain/` interfaces; concrete `data/`
  impls are built in `ViewerScreen`; tests inject fakes. Put new dependencies
  behind a `domain/` interface.

## Conventions

- Immutable state/entities; evolve via `copyWith`.
- Fail soft: wrap I/O and platform calls in try/catch, return null/empty and
  `debugPrint` rather than crash (see `ViewerController._loadImagesFromDirectory`'s
  permission-recovery flow).
- Guard native features with `Platform.isMacOS` etc. and catch
  `MissingPluginException` / `PlatformException`. Only macOS implements the native channel today.
- No hardcoded user-facing strings — everything goes through localizations.
- Supported formats live only in
  `lib/viewer/domain/constants/supported_image_extensions.dart`:
  `supportedImageExtensions` (Flutter-decoded, all platforms) and
  `systemDecodedImageExtensions` (`.avif .heic .heif .tif .tiff`, macOS ImageIO only).
  Use `platformImageExtensions`; keep README, `Info.plist` and Swift lists in sync.
- Never delete permanently: removal goes to the system Trash / Recycle Bin;
  copy/move never overwrite.
- Rotation is the one change written into originals: saved as you rotate (with
  Undo), rewritten in place so the file keeps its attributes. JPEG only changes
  the EXIF orientation; PNG keeps its metadata chunks (`copyPngMetadata`). An
  edited image's edits are turned to match (`ImageEdits.rotated`).
- Edits are non-destructive: an ordered list of `EditOperation`s per image in a
  hidden per-folder `.picavi.json` (`SidecarImageEditRepository`, temp file +
  rename). Operation coordinates are normalised (0–1) to the image at that step.
  Viewer rename/move/copy carry edits along. Only Export writes edited pixels, to
  new files that never overwrite.
- Sidecar is the source of truth, the catalog a cache: `PicaviSidecarStore`
  (`lib/core/sidecar/`) owns `.picavi.json`; each feature owns its fields of an
  image's entry (`edits`; `starred`/`caption`/`tags`/`hidden`/`location`/`people`) and keeps unknown
  ones. The SQLite catalog is rebuildable by re-indexing, except albums.
- One pixel pipeline: preview, viewer display (`EditedImageProvider`) and export
  all run `applyEdits` (`editor/data/pipeline/edit_pipeline.dart`) in an isolate.
  A new operation goes there plus its JSON in `EditOperation`.

## Localization

Flutter `gen-l10n`, config in `l10n.yaml`. ARB sources in `lib/l10n/`, template
`app_en.arb`, locales: en, es, hi, zh, mr, ar. To change a string: edit
`app_en.arb` (+ `@key` metadata), translate in the other `app_*.arb`, run
`flutter gen-l10n`. Read in widgets via `context.l10n.<key>`; pass strings into
non-widget layers as DTOs (`DirectoryAccessTexts`, `ImagePickerTexts`). Never edit
`lib/l10n/generated/`.

## Native integration

macOS forwards Finder "Open With" events into Flutter via
`MethodChannel('com.gyanoba.oiv/file_open')`. Dart: `NativeFileChannelService`;
Swift: `macos/Runner/AppDelegate.swift` + `MainFlutterWindow.swift`. Methods:
`consumePendingFiles`, `openFiles`, `pickImageFile`, `authorizeDirectoryAccess`,
`getDefaultViewerStatus`, `setAsDefaultViewer`, `moveToTrash`, `revealInFinder`,
`copyImageToClipboard`, `openWith`, `decodeImage`, `recognizeText`, `shareFiles`, `detectFaces` (folder access uses security-scoped
bookmarks). Per-platform "open with" registration: macOS `Info.plist`, Linux
`linux/oiv.desktop.in`, Windows registry. **Change channel names/payloads on the
Dart and Swift sides together.**

## Testing

`flutter_test` in `test/`. Prefer testing `ViewerController`/services against fake
interface implementations and asserting on the resulting `ViewerState` (see
`viewer_controller_test.dart`, `app_preferences_service_test.dart`).

## Gotchas

- Generated files (`lib/l10n/generated/`, Flutter plugin registrants) are not hand-editable.
- Zoom/pan is the custom `InteractiveImageViewer` (no `photo_view` dependency).
- Viewer keyboard shortcuts live in `ViewerScreen._shortcutActionFor`; on macOS the
  ⌘ shortcuts live in the menu bar (`viewer_menu_bar.dart`). Keep the list in
  `keyboard_shortcuts_dialog.dart` in sync.
- Window size/position are remembered (`WindowBoundsService`); macOS gets a native
  menu bar (`ViewerMenuBar`) and behind-window blur (`MainFlutterWindow.swift`).
- Dark theme only — no light theme.
- Use `AppImage` (handles raster + SVG), not raw `Image`.
- Loading thumbnails shimmer (`ShimmerImageFrame.builder`, or `AppImage.shimmerWhileLoading`),
  so `pumpAndSettle` times out in widget tests while one is still loading; pump fixed
  frames instead.
