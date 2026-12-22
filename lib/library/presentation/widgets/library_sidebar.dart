import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../../../core/l10n/l10n_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../domain/entities/catalog_image.dart';
import '../../domain/repositories/library_settings_repository.dart';
import '../models/folder_tree.dart';
import '../models/library_state.dart';
import 'library_photo_menu.dart' show showMenuAt;
import 'sidebar_rows.dart';

enum FolderAction { hide, show, reveal, removeFromLibrary }

enum AlbumAction { rename, delete }

/// All photos / Starred / Places / People, albums and the folder tree, in one
/// resizable outline. It remembers its width and which folders are collapsed.
class LibrarySidebar extends StatefulWidget {
  const LibrarySidebar({
    super.key,
    required this.state,
    required this.settings,
    this.openFolder,
    required this.onAllPhotos,
    required this.onStarred,
    required this.onPlaces,
    required this.onPeople,
    required this.onFolder,
    required this.onAlbum,
    required this.onAddFolder,
    required this.onFolderAction,
    required this.onCreateAlbum,
    required this.onAlbumAction,
  });

  static const double defaultWidth = 270;
  static const double minWidth = 200;
  static const double maxWidth = 520;

  /// What the sidebar leaves for the photos in a small window.
  static const double minContentWidth = 260;

  final LibraryState state;
  final LibrarySettingsRepository settings;

  /// The folder "Show the open folder in the list" goes to, if any. It need
  /// not be in the library.
  final String? openFolder;
  final VoidCallback onAllPhotos;
  final VoidCallback onStarred;
  final VoidCallback onPlaces;
  final VoidCallback onPeople;
  final ValueChanged<String> onFolder;
  final ValueChanged<int> onAlbum;
  final VoidCallback onAddFolder;
  final void Function(FolderNode folder, FolderAction action) onFolderAction;
  final VoidCallback onCreateAlbum;
  final void Function(Album album, AlbumAction action) onAlbumAction;

  @override
  State<LibrarySidebar> createState() => _LibrarySidebarState();
}

/// Identifies a row across rebuilds: its kind, then what it stands for.
typedef _RowKey = (String, Object?, Object?);

_RowKey _folderKey(FolderNode folder) => ('folder', folder.root, folder.path);

sealed class _Row {
  const _Row(this.key);

  final _RowKey key;
}

class _HeaderRow extends _Row {
  _HeaderRow(this.label, this.actions) : super(('header', label, null));

  final String label;
  final List<SidebarHeaderAction> actions;
}

class _PlaceholderRow extends _Row {
  const _PlaceholderRow(this.text) : super(const ('placeholder', null, null));

  final String text;
}

/// A row that shows something in the grid when clicked.
sealed class _EntryRow extends _Row {
  const _EntryRow(super.key, {required this.selected, required this.open});

  final bool selected;
  final VoidCallback open;
}

class _SourceRow extends _EntryRow {
  _SourceRow(
    LibrarySource source,
    this.icon,
    this.label, {
    required super.selected,
    required super.open,
  }) : super(('source', source, null));

  final IconData icon;
  final String label;
}

class _AlbumRow extends _EntryRow {
  _AlbumRow(this.album, {required super.selected, required super.open})
    : super(('album', album.id, null));

  final Album album;
}

class _FolderRow extends _EntryRow {
  _FolderRow(
    this.branch,
    this.depth, {
    required super.selected,
    required super.open,
  }) : super(_folderKey(branch.folder));

  final FolderBranch branch;
  final int depth;

  FolderNode get folder => branch.folder;
  bool get hasChildren => branch.children.isNotEmpty;
}

class _LibrarySidebarState extends State<LibrarySidebar> {
  static const double _verticalPadding = 8;
  static const double _indent = 14;

  final ScrollController _scroll = ScrollController();
  final FocusNode _focusNode = FocusNode(debugLabel: 'Library sidebar');

  late final Future<void> _restored;

  /// The width the user chose; null for the default.
  double? _width;
  double _dragStartWidth = 0;
  Set<String> _collapsed = const {};

  /// Every folder, hidden ones included.
  List<FolderNode> _folders = const [];

  /// The folder last found with the locate button: highlighted, and listed
  /// even if it is hidden.
  String? _located;

  /// The row the arrow keys start from.
  _RowKey? _cursor;

  /// The rows on display (those in collapsed folders left out), in order.
  List<_Row> _rows = const [];

  @override
  void initState() {
    super.initState();
    _rebuildFolders();
    _restored = _restore();
  }

  Future<void> _restore() async {
    final collapsed = await widget.settings.collapsedFolders();
    final width = await widget.settings.sidebarWidth();
    if (mounted) {
      setState(() {
        _collapsed = {...collapsed, ..._collapsed};
        _width ??= width;
      });
    }
  }

  @override
  void didUpdateWidget(LibrarySidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.state;
    final state = widget.state;
    if (!identical(before.roots, state.roots) ||
        !identical(before.folders, state.folders) ||
        !identical(before.hiddenFolders, state.hiddenFolders)) {
      _rebuildFolders();
    }
    if (widget.openFolder != oldWidget.openFolder) {
      _located = null;
    }
    // Picking photos moves on from the outline: give the keyboard back, so
    // Enter opens the photo and not a folder.
    if (_focusNode.hasPrimaryFocus &&
        !identical(before.selection, state.selection) &&
        state.selection.difference(before.selection).isNotEmpty) {
      _focusNode.parent?.requestFocus();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _rebuildFolders() {
    _folders = buildFolderTree(
      widget.state.roots,
      widget.state.folders,
      widget.state.hiddenFolders,
    );
  }

  bool _isListed(FolderNode node) =>
      widget.state.showHidden ||
      !node.isHidden ||
      node.isRoot ||
      node.path == _located;

  // -------------------------------------------------------------------------
  // Expanding and collapsing

  void _setCollapsed(Set<String> collapsed) {
    setState(() => _collapsed = collapsed);
    unawaited(
      _restored.then((_) {
        // Forget folders that left the library, but not ones that are only
        // missing for now (a scan is running, a disk is not connected).
        final roots = widget.state.roots;
        return widget.settings.setCollapsedFolders({
          for (final path in _collapsed)
            if (roots.any(
              (root) => p.equals(root, path) || p.isWithin(root, path),
            ))
              path,
        });
      }),
    );
  }

  void _setExpanded(FolderNode folder, bool expanded) {
    final next = {..._collapsed};
    if (expanded) {
      next.remove(folder.path);
    } else {
      next.add(folder.path);
      final cursor = _cursor;
      if (cursor != null &&
          cursor.$1 == 'folder' &&
          cursor.$2 == folder.root &&
          p.isWithin(folder.path, cursor.$3! as String)) {
        _cursor = _folderKey(folder);
      }
    }
    _setCollapsed(next);
  }

  bool _isExpanded(FolderBranch branch) =>
      !_collapsed.contains(branch.folder.path);

  // -------------------------------------------------------------------------
  // The open folder

  FolderNode? get _openFolderNode {
    final open = widget.openFolder;
    if (open == null) {
      return null;
    }
    for (final node in _folders) {
      if (p.equals(node.path, open)) {
        return node;
      }
    }
    return null;
  }

  void _locateOpenFolder() {
    final node = _openFolderNode;
    if (node == null) {
      return;
    }
    _located = node.path;
    _cursor = _folderKey(node);
    final next = {..._collapsed}
      ..removeWhere((path) => p.isWithin(path, node.path));
    if (next.length != _collapsed.length) {
      _setCollapsed(next);
    } else {
      setState(() {});
    }
    _showRow(_folderKey(node), center: true);
  }

  /// Scrolls to a row once the next frame has laid it out.
  void _showRow(_RowKey key, {bool center = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) {
        return;
      }
      var top = 0.0;
      double? height;
      for (final row in _rows) {
        final extent = _extentOf(row);
        if (row.key == key) {
          height = extent;
          break;
        }
        top += extent;
      }
      if (height == null) {
        return;
      }
      // The first and last rows bring the padding along.
      final bottom = top + height + 2 * _verticalPadding;
      final position = _scroll.position;
      final view = position.viewportDimension;
      if (top >= position.pixels && bottom <= position.pixels + view) {
        return;
      }
      final target =
          (center
                  ? (top + bottom - view) / 2
                  : top < position.pixels
                  ? top
                  : bottom - view)
              .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (center) {
        unawaited(
          position.animateTo(
            target,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          ),
        );
      } else {
        position.jumpTo(target);
      }
    });
  }

  // -------------------------------------------------------------------------
  // Clicks, menus and keys

  void _open(_EntryRow row) {
    setState(() {
      _cursor = row.key;
      if (row is! _FolderRow || row.folder.path != _located) {
        _located = null;
      }
    });
    _focusNode.requestFocus();
    row.open();
  }

  void _openMenu(_EntryRow row, Offset at) {
    switch (row) {
      case _SourceRow():
        break;
      case _AlbumRow(:final album):
        unawaited(
          _showMenu(
            at,
            _albumMenu(),
            (action) => widget.onAlbumAction(album, action),
          ),
        );
      case _FolderRow(:final folder):
        unawaited(
          _showMenu(at, _folderMenu(folder), (action) {
            if (action == FolderAction.hide && folder.path == _located) {
              setState(() => _located = null);
            }
            widget.onFolderAction(folder, action);
          }),
        );
    }
  }

  List<PopupMenuEntry<AlbumAction>> _albumMenu() {
    final l10n = context.l10n;
    return [
      PopupMenuItem(
        value: AlbumAction.rename,
        child: Text(l10n.libraryRenameAlbum),
      ),
      PopupMenuItem(
        value: AlbumAction.delete,
        child: Text(l10n.libraryDeleteAlbum),
      ),
    ];
  }

  List<PopupMenuEntry<FolderAction>> _folderMenu(FolderNode folder) {
    final l10n = context.l10n;
    return [
      if (folder.isHidden)
        PopupMenuItem(
          value: FolderAction.show,
          child: Text(l10n.libraryShowFolder),
        )
      else
        PopupMenuItem(
          value: FolderAction.hide,
          child: Text(l10n.libraryHideFolder),
        ),
      PopupMenuItem(
        value: FolderAction.reveal,
        child: Text(l10n.libraryRevealFolder),
      ),
      if (folder.isRoot)
        PopupMenuItem(
          value: FolderAction.removeFromLibrary,
          child: Text(l10n.libraryRemoveFolder),
        ),
    ];
  }

  /// Belongs to the sidebar rather than the row, so a rescan that moves or
  /// removes the row doesn't swallow the choice.
  Future<void> _showMenu<T>(
    Offset at,
    List<PopupMenuEntry<T>> items,
    ValueChanged<T> onSelected,
  ) async {
    final action = await showMenuAt(context, at, items);
    if (action != null && mounted) {
      onSelected(action);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (!node.hasPrimaryFocus ||
        event is KeyUpEvent ||
        keyboard.isMetaPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final entries = _rows.whereType<_EntryRow>().toList();
    var index = entries.indexWhere((row) => row.key == _cursor);
    if (index < 0) {
      index = entries.indexWhere((row) => row.selected);
    }
    final row = entries[math.max(index, 0)];
    final rtl = Directionality.of(context) == TextDirection.rtl;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _moveCursor(entries[math.min(index + 1, entries.length - 1)]);
      case LogicalKeyboardKey.arrowUp:
        _moveCursor(entries[math.max(index - 1, 0)]);
      case LogicalKeyboardKey.arrowRight:
        rtl ? _keyCollapse(row, entries) : _keyExpand(row, entries);
      case LogicalKeyboardKey.arrowLeft:
        rtl ? _keyExpand(row, entries) : _keyCollapse(row, entries);
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when !row.selected && event is KeyDownEvent:
        _open(row);
      default:
        // Enter on what is already shown is left to the screen, which opens
        // the selected photo.
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  void _moveCursor(_EntryRow row) {
    setState(() => _cursor = row.key);
    _showRow(row.key);
  }

  void _keyExpand(_EntryRow row, List<_EntryRow> entries) {
    if (row is! _FolderRow || !row.hasChildren) {
      return;
    }
    if (_isExpanded(row.branch)) {
      _moveCursor(entries[entries.indexOf(row) + 1]);
    } else {
      _setExpanded(row.folder, true);
    }
  }

  void _keyCollapse(_EntryRow row, List<_EntryRow> entries) {
    if (row is! _FolderRow) {
      return;
    }
    final parent = row.branch.parent;
    if (row.hasChildren && _isExpanded(row.branch)) {
      _setExpanded(row.folder, false);
    } else if (parent != null) {
      final key = _folderKey(parent.folder);
      _moveCursor(entries.firstWhere((entry) => entry.key == key));
    }
  }

  // -------------------------------------------------------------------------
  // Width

  double get _effectiveWidth {
    final room =
        MediaQuery.sizeOf(context).width - LibrarySidebar.minContentWidth;
    return (_width ?? LibrarySidebar.defaultWidth).clamp(
      LibrarySidebar.minWidth,
      room.clamp(LibrarySidebar.minWidth, LibrarySidebar.maxWidth),
    );
  }

  void _resize(double delta) {
    setState(() {
      _width = _dragStartWidth + delta;
      _width = _effectiveWidth;
    });
  }

  void _resetWidth() {
    setState(() => _width = null);
    unawaited(widget.settings.setSidebarWidth(null));
  }

  // -------------------------------------------------------------------------

  /// Rows have fixed heights, which grow with the system's text size.
  double _extentOf(_Row row) {
    final extraText = math.max(
      0.0,
      MediaQuery.textScalerOf(context).scale(20) - 20,
    );
    return extraText +
        switch (row) {
          _HeaderRow() => 52,
          _PlaceholderRow() => 44,
          _EntryRow() => 40,
        };
  }

  List<TreeViewNode<_Row>> _buildTree() {
    final l10n = context.l10n;
    final state = widget.state;
    final branches = nestFolders(_folders.where(_isListed));

    final parents = <String>{};
    void collectParents(List<FolderBranch> level) {
      for (final branch in level) {
        if (branch.children.isNotEmpty) {
          parents.add(branch.folder.path);
          collectParents(branch.children);
        }
      }
    }

    collectParents(branches);

    TreeViewNode<_Row> source(
      LibrarySource source,
      IconData icon,
      String label,
      VoidCallback open,
    ) => TreeViewNode(
      _SourceRow(
        source,
        icon,
        label,
        selected: state.source == source,
        open: open,
      ),
    );

    TreeViewNode<_Row> folder(FolderBranch branch, int depth) => TreeViewNode(
      _FolderRow(
        branch,
        depth,
        selected:
            state.source == LibrarySource.folder &&
            state.folder == branch.folder.path,
        open: () => widget.onFolder(branch.folder.path),
      ),
      expanded: _isExpanded(branch),
      children: [for (final child in branch.children) folder(child, depth + 1)],
    );

    return [
      source(
        LibrarySource.allPhotos,
        Icons.photo_library_outlined,
        l10n.libraryAllPhotos,
        widget.onAllPhotos,
      ),
      source(
        LibrarySource.starred,
        Icons.star_outline_rounded,
        l10n.libraryStarred,
        widget.onStarred,
      ),
      source(
        LibrarySource.places,
        Icons.place_outlined,
        l10n.placesTitle,
        widget.onPlaces,
      ),
      source(
        LibrarySource.people,
        Icons.people_outline,
        l10n.peopleTitle,
        widget.onPeople,
      ),
      TreeViewNode(
        _HeaderRow(l10n.libraryAlbums, [
          SidebarHeaderAction(
            tooltip: l10n.libraryNewAlbum,
            icon: Icons.add,
            onPressed: widget.onCreateAlbum,
          ),
        ]),
      ),
      if (state.albums.isEmpty)
        TreeViewNode(_PlaceholderRow(l10n.libraryNoAlbums)),
      for (final album in state.albums)
        TreeViewNode(
          _AlbumRow(
            album,
            selected:
                state.source == LibrarySource.album &&
                state.albumId == album.id,
            open: () => widget.onAlbum(album.id),
          ),
        ),
      TreeViewNode(
        _HeaderRow(l10n.libraryFolders, [
          SidebarHeaderAction(
            tooltip: l10n.libraryLocateOpenFolder,
            icon: Icons.my_location,
            onPressed: _openFolderNode == null ? null : _locateOpenFolder,
          ),
          SidebarHeaderAction(
            tooltip: l10n.libraryExpandAll,
            icon: Icons.unfold_more,
            onPressed: parents.any(_collapsed.contains)
                ? () => _setCollapsed(_collapsed.difference(parents))
                : null,
          ),
          SidebarHeaderAction(
            tooltip: l10n.libraryCollapseAll,
            icon: Icons.unfold_less,
            onPressed: _collapsed.containsAll(parents)
                ? null
                : () => _setCollapsed({..._collapsed, ...parents}),
          ),
          SidebarHeaderAction(
            tooltip: l10n.libraryAddFolder,
            icon: Icons.add,
            onPressed: widget.onAddFolder,
          ),
        ]),
      ),
      for (final branch in branches) folder(branch, 0),
    ];
  }

  static Iterable<_Row> _onDisplay(List<TreeViewNode<_Row>> nodes) sync* {
    for (final node in nodes) {
      yield node.content;
      if (node.isExpanded) {
        yield* _onDisplay(node.children);
      }
    }
  }

  Widget _buildRow(_Row row, double width) {
    final focused = _focusNode.hasPrimaryFocus && row.key == _cursor;
    final child = switch (row) {
      _HeaderRow() => SidebarHeader(label: row.label, actions: row.actions),
      _PlaceholderRow() => SidebarPlaceholder(text: row.text),
      _SourceRow() => SidebarEntry(
        icon: row.icon,
        label: row.label,
        selected: row.selected,
        focused: focused,
        onTap: () => _open(row),
      ),
      _AlbumRow(:final album) => SidebarEntry(
        icon: Icons.collections_bookmark_outlined,
        label: album.name,
        count: album.imageCount,
        selected: row.selected,
        focused: focused,
        onTap: () => _open(row),
        onMenu: (at) => _openMenu(row, at),
      ),
      _FolderRow(:final folder) => SidebarEntry(
        icon: folder.isRoot
            ? Icons.folder_special_outlined
            : Icons.folder_outlined,
        label: folder.name,
        tooltip: folder.path,
        count: folder.imageCount,
        // Very deep folders stop indenting, so their names stay readable.
        indent: math.min(row.depth * _indent, math.max(0, width - 130)),
        expanded: row.hasChildren ? _isExpanded(row.branch) : null,
        onToggle: () => _setExpanded(folder, !_isExpanded(row.branch)),
        dimmed: folder.isHidden,
        located: folder.path == _located,
        selected: row.selected,
        focused: focused,
        onTap: () => _open(row),
        onMenu: (at) => _openMenu(row, at),
      ),
    };
    return SizedBox(
      key: ValueKey(row.key),
      width: width,
      // The outline is one stop for the Tab key; arrows move inside it.
      child: row is _EntryRow ? ExcludeFocus(child: child) : child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = _effectiveWidth;
    final tree = _buildTree();
    _rows = _onDisplay(tree).toList();

    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.panel,
        child: Row(
          children: [
            Expanded(
              child: Focus(
                focusNode: _focusNode,
                onKeyEvent: _onKey,
                onFocusChange: (_) => setState(() {}),
                // The nodes are rebuilt from our own state each time and
                // never toggled through the TreeView: it can't replace its
                // nodes while it animates them, and a scan does so any time.
                child: TreeView<_Row>(
                  tree: tree,
                  verticalDetails: ScrollableDetails.vertical(
                    controller: _scroll,
                  ),
                  // Its own indentation is always from the left.
                  indentation: TreeViewIndentationType.none,
                  addAutomaticKeepAlives: false,
                  addRepaintBoundaries: false,
                  treeRowBuilder: (node) => TreeRow(
                    extent: FixedTreeRowExtent(_extentOf(node.content)),
                    padding: TreeRowPadding(
                      leading: identical(node.content, _rows.first)
                          ? _verticalPadding
                          : 0,
                      trailing: identical(node.content, _rows.last)
                          ? _verticalPadding
                          : 0,
                    ),
                  ),
                  treeNodeBuilder: (context, node, _) => _buildRow(
                    node.content,
                    width - SidebarResizeHandle.width,
                  ),
                ),
              ),
            ),
            SidebarResizeHandle(
              onStart: () => _dragStartWidth = _effectiveWidth,
              onUpdate: _resize,
              onEnd: () => unawaited(widget.settings.setSidebarWidth(_width)),
              onReset: _resetWidth,
            ),
          ],
        ),
      ),
    );
  }
}
