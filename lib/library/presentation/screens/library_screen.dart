import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

import '../../../collage/data/raster_collage_service.dart';
import '../../../collage/domain/collage_options.dart';
import '../../../collage/presentation/collage_dialogs.dart';
import '../../../core/l10n/l10n_extensions.dart';
import '../../../print_photos/presentation/print_flow.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewer/domain/services/file_operations_service.dart';
import '../../../viewer/presentation/widgets/viewer_actions_menu.dart'
    show shareAnchorFor, trashNameFor;
import '../../data/library_services.dart';
import '../../domain/entities/catalog_image.dart';
import '../controllers/library_controller.dart';
import '../controllers/people_controller.dart';
import '../models/folder_tree.dart';
import '../models/library_state.dart';
import '../widgets/library_dialogs.dart';
import '../widgets/library_grid.dart';
import '../widgets/library_photo_menu.dart';
import '../widgets/library_sidebar.dart';
import '../widgets/people_view.dart';
import '../widgets/places_map.dart';
import 'duplicates_screen.dart';
import 'import_screen.dart';

/// Picasa-style library: every photo in the watched folders, by folder,
/// album or month. Pops with the path of a photo to open in the viewer.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.services,
    required this.pickFolder,
    this.openImagePath,
  });

  final LibraryServices services;

  /// The image open in the viewer, if any.
  final String? openImagePath;

  /// Asks the user for a folder to add; null if cancelled.
  final Future<String?> Function() pickFolder;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  static double _tileExtent = 170;

  late final LibraryController _controller;
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  Timer? _searchDebounce;
  final GlobalKey _shareKey = GlobalKey();
  final GlobalKey _selectionBarKey = GlobalKey();

  /// Room kept where the selection bar was just after a click closed it.
  double _heldBarHeight = 0;
  Timer? _heldBarTimer;

  /// Made when People is first opened; it keeps scanning in the background.
  PeopleController? _people;

  /// Photos of the map marker that was clicked in Places.
  List<CatalogImage> _placeCluster = const [];
  int? _lastNoticeId;

  @override
  void initState() {
    super.initState();
    final services = widget.services;
    _controller = LibraryController(
      catalog: services.catalog,
      indexer: services.indexer,
      settings: services.settings,
      photoInfo: services.photoInfo,
      fileOperations: services.fileOperations,
      duplicateFinder: services.duplicateFinder,
    )..addListener(_onChanged);
    unawaited(_controller.open());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _heldBarTimer?.cancel();
    _search.dispose();
    _scroll.dispose();
    _people?.dispose();
    _controller
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  void _onChanged() {
    final notice = _controller.state.notice;
    if (notice != null && notice.id != _lastNoticeId) {
      _lastNoticeId = notice.id;
      final l10n = context.l10n;
      final bin = trashNameFor(l10n);
      final message = switch (notice.type) {
        LibraryNoticeType.saveFailed => l10n.photoInfoSaveFailedNotice,
        LibraryNoticeType.albumCreated => l10n.libraryAlbumCreated(
          notice.detail ?? '',
        ),
        LibraryNoticeType.addedToAlbum => l10n.libraryAddedToAlbum(
          notice.count,
        ),
        LibraryNoticeType.removedFromAlbum => l10n.libraryRemovedFromAlbum(
          notice.count,
        ),
        LibraryNoticeType.movedToTrash => l10n.movedToTrashNotice(
          notice.count,
          bin,
        ),
        LibraryNoticeType.trashFailed => l10n.trashFailedNotice(
          notice.count,
          bin,
        ),
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
    setState(() {});
  }

  // -------------------------------------------------------------------------

  Future<void> _addFolder() async {
    final folder = await widget.pickFolder();
    if (folder != null) {
      await _controller.addRoot(folder);
    }
  }

  void _onSearchChanged(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 250),
      () => unawaited(_controller.setSearchText(text)),
    );
  }

  void _onTap(CatalogImage image) {
    final barHeight = _selectionBarKey.currentContext?.size?.height;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed) {
      _controller.selectRange(image.path);
    } else if (keyboard.isMetaPressed || keyboard.isControlPressed) {
      _controller.toggleSelection(image.path);
    } else {
      _controller.click(image.path);
    }
    if (barHeight != null && _controller.state.selection.isEmpty) {
      _holdBarSpace(barHeight);
    }
  }

  /// Keeps the grid from moving under the pointer when a click closes the
  /// selection bar, as it may be the first of a double-click.
  void _holdBarSpace(double height) {
    _heldBarTimer?.cancel();
    _heldBarHeight = height;
    _heldBarTimer = Timer(
      photoDoubleClickTime,
      () => setState(() => _heldBarHeight = 0),
    );
  }

  List<CatalogImage> get _selectedPhotos => [
    for (final image in _controller.state.images)
      if (_controller.state.selection.contains(image.path)) image,
  ];

  /// Right-click: the menu acts on the whole selection if [image] is part of
  /// it, otherwise on [image] alone.
  Future<void> _onContextMenu(CatalogImage image, Offset position) async {
    if (!_controller.state.selection.contains(image.path)) {
      _controller.select(image.path);
    }
    await _showPhotoMenu(
      position,
      PhotoActions(
        _selectedPhotos,
        canShare: _controller.canShare,
        inAlbum: _controller.state.source == LibrarySource.album,
      ),
      current: () => _selectedPhotos,
    );
  }

  /// People's photos aren't part of the library's selection, so only what
  /// works on the file itself is offered.
  Future<void> _onPersonContextMenu(
    CatalogImage image,
    Offset position,
  ) => _showPhotoMenu(
    position,
    PhotoActions([image], canShare: _controller.canShare, canOrganize: false),
    current: () => [
      for (final photo in _people?.state.personImages ?? const <CatalogImage>[])
        if (photo.path == image.path) photo,
    ],
  );

  /// [current] re-reads the photos after the menu closes: a rescan may have
  /// dropped some while it was open.
  Future<void> _showPhotoMenu(
    Offset position,
    PhotoActions actions, {
    required List<CatalogImage> Function() current,
  }) async {
    final l10n = context.l10n;
    final action = await showMenuAt(context, position, actions.menuItems(l10n));
    if (action == null || !mounted) {
      return;
    }
    if (action == PhotoAction.addToAlbum) {
      final album = await showMenuAt(
        context,
        position,
        albumMenuItems(l10n, _controller.state.albums),
      );
      if (album != null && mounted && current().isNotEmpty) {
        await _addToAlbum(album);
      }
      return;
    }
    final photos = current();
    if (photos.isNotEmpty) {
      await _runPhotoAction(
        action,
        photos,
        ShareAnchor(position.dx, position.dy, 1, 1),
      );
    }
  }

  /// Runs an action of the selection bar or the context menu.
  Future<void> _runPhotoAction(
    PhotoAction action,
    List<CatalogImage> photos,
    ShareAnchor shareAnchor,
  ) async {
    switch (action) {
      case PhotoAction.open:
        _open(photos.first);
      case PhotoAction.star:
        await _controller.toggleStarSelection();
      case PhotoAction.addToAlbum:
        break; // Picks an album first; see [_addToAlbum].
      case PhotoAction.setLocation:
        await _setLocation(photos);
      case PhotoAction.print:
        await _print(photos);
      case PhotoAction.collage:
        await _makeCollage(photos);
      case PhotoAction.share:
        await _controller.sharePhotos([
          for (final photo in photos) photo.path,
        ], shareAnchor);
      case PhotoAction.removeFromAlbum:
        await _controller.removeSelectionFromAlbum();
      case PhotoAction.hide:
        await _controller.setSelectionHidden(
          !photos.every((photo) => photo.info.hidden),
        );
      case PhotoAction.reveal:
        await widget.services.fileOperations.reveal(photos.first.path);
      case PhotoAction.moveToTrash:
        await _moveToTrash(photos);
    }
  }

  /// Adds the selection to the album picked from [albumMenuItems].
  Future<void> _addToAlbum(int choice) => choice == newAlbumChoice
      ? _createAlbum()
      : _controller.addSelectionToAlbum(choice);

  Future<void> _moveToTrash(List<CatalogImage> photos) async {
    final l10n = context.l10n;
    final bin = trashNameFor(l10n);
    final ok = await confirm(
      context,
      title: l10n.trashConfirmTitle(photos.length, bin),
      message: l10n.trashConfirmMessage(bin),
      confirmLabel: l10n.moveToTrashAction(photos.length, bin),
    );
    if (!ok || !mounted) {
      return;
    }
    await _controller.moveToTrash([for (final photo in photos) photo.path]);
    if (mounted && _controller.state.source == LibrarySource.people) {
      await _people?.reload();
    }
  }

  void _open(CatalogImage image) {
    Navigator.of(context).pop<String>(image.path);
  }

  Future<void> _onFolderAction(FolderNode node, FolderAction action) async {
    final l10n = context.l10n;
    switch (action) {
      case FolderAction.hide:
        await _controller.setFolderHidden(node.path, true);
      case FolderAction.show:
        await _controller.setFolderHidden(node.path, false);
      case FolderAction.reveal:
        await widget.services.fileOperations.reveal(node.path);
      case FolderAction.removeFromLibrary:
        final ok = await confirm(
          context,
          title: l10n.libraryRemoveFolderTitle,
          message: l10n.libraryRemoveFolderMessage(node.path),
          confirmLabel: l10n.libraryRemoveFolder,
        );
        if (ok) {
          await _controller.removeRoot(node.path);
        }
    }
  }

  /// The folder of the selected photo, else the one being browsed, else that
  /// of the image open in the viewer.
  String? _openFolder(LibraryState state) {
    if (state.selection.isNotEmpty) {
      final anchor = state.anchorPath;
      return p.dirname(
        state.selection.contains(anchor) ? anchor! : state.selection.first,
      );
    }
    if (state.source == LibrarySource.folder && state.folder != null) {
      return state.folder;
    }
    final openImage = widget.openImagePath;
    return openImage == null ? null : p.dirname(openImage);
  }

  Future<void> _createAlbum() async {
    final l10n = context.l10n;
    final name = await showAlbumNameDialog(
      context,
      title: l10n.libraryNewAlbum,
      confirmLabel: l10n.libraryCreate,
    );
    if (name != null) {
      final album = await _controller.createAlbum(name);
      if (_controller.state.selection.isEmpty) {
        await _controller.showAlbum(album.id);
      }
    }
  }

  Future<void> _onAlbumAction(Album album, AlbumAction action) async {
    final l10n = context.l10n;
    switch (action) {
      case AlbumAction.rename:
        final name = await showAlbumNameDialog(
          context,
          title: l10n.libraryRenameAlbum,
          confirmLabel: l10n.saveLabel,
          initial: album.name,
        );
        if (name != null) {
          await _controller.renameAlbum(album.id, name);
        }
      case AlbumAction.delete:
        final ok = await confirm(
          context,
          title: l10n.libraryDeleteAlbumTitle(album.name),
          message: l10n.libraryDeleteAlbumMessage,
          confirmLabel: l10n.libraryDeleteAlbum,
        );
        if (ok) {
          await _controller.deleteAlbum(album.id);
        }
    }
  }

  Future<void> _openImport() async {
    final services = widget.services;
    final destination = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ImportScreen(
          service: services.importService,
          settings: services.settings,
          thumbnails: services.thumbnails,
          defaultDestination: services.defaultImportDestination,
          pickFolder: widget.pickFolder,
        ),
      ),
    );
    if (destination == null) {
      return;
    }
    final watched = _controller.state.roots.any(
      (root) => p.equals(root, destination) || p.isWithin(root, destination),
    );
    // Imported photos belong in the library: watch their folder if needed.
    if (watched) {
      _controller.reindex();
    } else {
      await _controller.addRoot(destination);
    }
  }

  Future<void> _makeCollage(List<CatalogImage> selected) async {
    if (selected.length < 2) {
      return;
    }
    final options = await showCollageOptionsDialog(
      context,
      photoCount: selected.length,
    );
    if (options == null || !mounted) {
      return;
    }
    final directory = await widget.pickFolder();
    if (directory == null || !mounted) {
      return;
    }
    final written = await createCollageWithProgress(
      context,
      service: RasterCollageService(pixelSource: widget.services.pixelSource),
      photos: [
        for (final image in selected) CollagePhoto(image.path, image.edits),
      ],
      options: options,
      directory: directory,
    );
    if (!mounted) {
      return;
    }
    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          written.isEmpty
              ? l10n.collageFailed
              : l10n.collageSaved(written.length, p.basename(written.first)),
        ),
      ),
    );
    _controller.reindex();
  }

  Future<void> _openDuplicates() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DuplicatesScreen(
          controller: _controller,
          cache: widget.services.thumbnails,
        ),
      ),
    );
  }

  void _handleEscape() {
    if (_controller.state.selection.isNotEmpty) {
      _controller.clearSelection();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _openSelected() {
    final selected = _controller.state.selectedInOrder;
    if (selected.length == 1) {
      Navigator.of(context).pop<String>(selected.single);
    }
  }

  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = _controller.state;
    final useMeta = Platform.isMacOS;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _handleEscape,
        const SingleActivator(LogicalKeyboardKey.enter): _openSelected,
        SingleActivator(
          LogicalKeyboardKey.keyA,
          meta: useMeta,
          control: !useMeta,
        ): _controller.selectAll,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: const Color(0xFF0C0C10),
          appBar: AppBar(
            leadingWidth: 200,
            leading: const Align(
              alignment: AlignmentDirectional.centerEnd,
              child: BackButton(),
            ),
            title: Text(l10n.libraryTitle),
            actions: [
              SizedBox(
                width: 260,
                height: 38,
                child: TextField(
                  controller: _search,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: l10n.librarySearchHint,
                    prefixIcon: const Icon(Icons.search, size: 18),
                    isDense: true,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    suffixIcon: _search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: l10n.libraryClearSearch,
                            icon: const Icon(Icons.close, size: 16),
                            onPressed: () {
                              _search.clear();
                              _onSearchChanged('');
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: Tooltip(
                  message: l10n.libraryThumbnailSize,
                  child: Slider(
                    value: _tileExtent,
                    min: 100,
                    max: 300,
                    onChanged: (value) => setState(() => _tileExtent = value),
                  ),
                ),
              ),
              IconButton(
                tooltip: state.showHidden
                    ? l10n.libraryHideHidden
                    : l10n.libraryShowHidden,
                isSelected: state.showHidden,
                icon: const Icon(Icons.visibility_off_outlined),
                selectedIcon: const Icon(Icons.visibility_outlined),
                onPressed: () =>
                    unawaited(_controller.setShowHidden(!state.showHidden)),
              ),
              IconButton(
                tooltip: l10n.importTitle,
                icon: const Icon(Icons.download_for_offline_outlined),
                onPressed: () => unawaited(_openImport()),
              ),
              IconButton(
                tooltip: l10n.duplicatesTitle,
                icon: const Icon(Icons.difference_outlined),
                onPressed: state.hasRoots
                    ? () => unawaited(_openDuplicates())
                    : null,
              ),
              IconButton(
                tooltip: l10n.libraryRescan,
                icon: const Icon(Icons.refresh),
                onPressed: state.hasRoots && !state.isIndexing
                    ? _controller.reindex
                    : null,
              ),
              const SizedBox(width: 12),
            ],
            bottom: state.isIndexing
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(2),
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      value: state.progress!.found == 0
                          ? null
                          : state.progress!.processed / state.progress!.found,
                    ),
                  )
                : null,
          ),
          body: Row(
            children: [
              LibrarySidebar(
                state: state,
                settings: widget.services.settings,
                openFolder: _openFolder(state),
                onAllPhotos: () => unawaited(_controller.showAllPhotos()),
                onStarred: () => unawaited(_controller.showStarred()),
                onPeople: () {
                  if (_people == null) {
                    final services = widget.services;
                    _people = PeopleController(
                      catalog: services.catalog,
                      detector: services.faceDetector,
                      photoInfo: services.photoInfo,
                    );
                    unawaited(_people!.open());
                  } else {
                    unawaited(_people!.reload());
                  }
                  _controller.clearSelection();
                  unawaited(_controller.showPeople());
                },
                onPlaces: () {
                  setState(() => _placeCluster = const []);
                  unawaited(_controller.showPlaces());
                },
                onFolder: (folder) => unawaited(_controller.showFolder(folder)),
                onAlbum: (id) => unawaited(_controller.showAlbum(id)),
                onAddFolder: () => unawaited(_addFolder()),
                onFolderAction: (node, action) =>
                    unawaited(_onFolderAction(node, action)),
                onCreateAlbum: () => unawaited(_createAlbum()),
                onAlbumAction: (album, action) =>
                    unawaited(_onAlbumAction(album, action)),
              ),
              Expanded(
                child: Column(
                  children: [
                    Expanded(child: _buildContent(state)),
                    if (state.selection.isNotEmpty &&
                        state.source != LibrarySource.people)
                      _buildSelectionBar(state)
                    else if (_heldBarHeight > 0)
                      SizedBox(height: _heldBarHeight),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(LibraryState state) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!state.hasRoots) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.photo_library_outlined, size: 56),
              const SizedBox(height: 16),
              Text(l10n.libraryEmptyTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                l10n.libraryEmptyMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => unawaited(_addFolder()),
                icon: const Icon(Icons.create_new_folder_outlined),
                label: Text(l10n.libraryAddFolder),
              ),
            ],
          ),
        ),
      );
    }
    if (state.source == LibrarySource.people && _people != null) {
      return PeopleView(
        controller: _people!,
        cache: widget.services.thumbnails,
        onOpen: _open,
        onContextMenu: (image, position) =>
            unawaited(_onPersonContextMenu(image, position)),
      );
    }
    if (state.source == LibrarySource.places && state.images.isNotEmpty) {
      return _buildPlaces(state);
    }
    if (state.images.isEmpty) {
      if (state.source == LibrarySource.places && !state.isIndexing) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              l10n.placesEmpty,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.white70,
              ),
            ),
          ),
        );
      }
      return Center(
        child: Text(
          state.isIndexing
              ? l10n.libraryScanning(state.progress!.found)
              : state.searchText.isNotEmpty
              ? l10n.libraryNoMatches
              : l10n.libraryNothingHere,
          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
        ),
      );
    }
    return LibraryGrid(
      images: state.images,
      selection: state.selection,
      cache: widget.services.thumbnails,
      tileExtent: _tileExtent,
      groupByMonth: state.groupsByMonth,
      scrollController: _scroll,
      onTap: _onTap,
      onOpen: _open,
      onContextMenu: (image, position) =>
          unawaited(_onContextMenu(image, position)),
    );
  }

  Widget _buildPlaces(LibraryState state) {
    final l10n = context.l10n;
    // Keep the cluster's photos current (stars, selection) after refreshes.
    final current = {for (final image in state.images) image.path: image};
    final cluster = [
      for (final image in _placeCluster)
        if (current[image.path] != null) current[image.path]!,
    ];
    return Column(
      children: [
        Expanded(
          child: PlacesMap(
            images: state.images,
            cache: widget.services.thumbnails,
            onClusterSelected: (images) =>
                setState(() => _placeCluster = images),
          ),
        ),
        if (cluster.isNotEmpty)
          SizedBox(
            height: 230,
            child: Material(
              color: AppColors.panel,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(l10n.libraryPhotoCount(cluster.length)),
                        ),
                        IconButton(
                          tooltip: l10n.cancelLabel,
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () =>
                              setState(() => _placeCluster = const []),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LibraryGrid(
                      images: cluster,
                      selection: state.selection,
                      cache: widget.services.thumbnails,
                      tileExtent: 150,
                      groupByMonth: false,
                      onTap: _onTap,
                      onOpen: _open,
                      onContextMenu: (image, position) =>
                          unawaited(_onContextMenu(image, position)),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _print(List<CatalogImage> selected) async {
    final ok = await printPhotos(context, [
      for (final image in selected) CollagePhoto(image.path, image.edits),
    ], pixelSource: widget.services.pixelSource);
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.printFailed)));
    }
  }

  Future<void> _setLocation(List<CatalogImage> selected) async {
    final choice = await showLocationPicker(
      context,
      initial: selected
          .map((image) => image.location)
          .firstWhere((point) => point != null, orElse: () => null),
      canRemove: selected.any((image) => image.info.location != null),
    );
    if (choice != null) {
      await _controller.setSelectionLocation(choice.point);
    }
  }

  Widget _buildSelectionBar(LibraryState state) {
    final l10n = context.l10n;
    final selected = _selectedPhotos;
    final actions = PhotoActions(
      selected,
      canShare: _controller.canShare,
      inAlbum: state.source == LibrarySource.album,
    );

    return Material(
      key: _selectionBarKey,
      color: AppColors.panel,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        // Actions wrap onto a second line when the window is narrow.
        child: Row(
          children: [
            Text(l10n.selectionCount(selected.length)),
            const SizedBox(width: 12),
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final action in actions.forBar)
                    if (action == PhotoAction.addToAlbum)
                      PopupMenuButton<int>(
                        tooltip: l10n.libraryAddToAlbum,
                        onSelected: (album) => unawaited(_addToAlbum(album)),
                        itemBuilder: (context) =>
                            albumMenuItems(l10n, state.albums),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Icon(actions.icon(action), size: 18),
                              const SizedBox(width: 6),
                              Text(actions.label(l10n, action)),
                            ],
                          ),
                        ),
                      )
                    else
                      TextButton.icon(
                        key: action == PhotoAction.share ? _shareKey : null,
                        onPressed: () => unawaited(
                          _runPhotoAction(
                            action,
                            selected,
                            shareAnchorFor(_shareKey),
                          ),
                        ),
                        icon: Icon(actions.icon(action)),
                        label: Text(actions.label(l10n, action)),
                      ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.clearSelectionTooltip,
              onPressed: _controller.clearSelection,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
