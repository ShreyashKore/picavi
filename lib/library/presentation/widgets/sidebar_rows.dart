import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n_extensions.dart';

/// A clickable row of the library sidebar: a source, an album or a folder.
class SidebarEntry extends StatefulWidget {
  const SidebarEntry({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count = 0,
    this.indent,
    this.expanded,
    this.onToggle,
    this.dimmed = false,
    this.located = false,
    this.focused = false,
    this.tooltip,
    this.onMenu,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int count;

  /// Null for rows outside the folder tree, which have no chevron column.
  final double? indent;

  /// Whether the sub-folders are shown; null for a folder without any.
  final bool? expanded;
  final VoidCallback? onToggle;
  final bool dimmed;

  /// Found with "Show the open folder in the list".
  final bool located;

  /// Where the keyboard is.
  final bool focused;
  final String? tooltip;

  /// Opens the row's menu at a global position (right-click or "…").
  final ValueChanged<Offset>? onMenu;

  @override
  State<SidebarEntry> createState() => _SidebarEntryState();
}

class _SidebarEntryState extends State<SidebarEntry> {
  Offset _pointer = Offset.zero;

  void _handleTap() {
    // Control-click is macOS's other right-click.
    final onMenu = widget.onMenu;
    if (onMenu != null &&
        defaultTargetPlatform == TargetPlatform.macOS &&
        HardwareKeyboard.instance.isControlPressed) {
      onMenu(_pointer);
    } else {
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final SidebarEntry(
      :icon,
      :label,
      :selected,
      :count,
      :indent,
      :expanded,
      :onToggle,
      :dimmed,
      :located,
      :focused,
      :tooltip,
      :onMenu,
    ) = widget;
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final tile = ListTile(
      dense: true,
      selected: selected,
      contentPadding: EdgeInsetsDirectional.only(
        start: indent == null ? 16 : 2 + indent,
        end: 4,
      ),
      visualDensity: const VisualDensity(vertical: -2),
      horizontalTitleGap: 12,
      minLeadingWidth: 18,
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (indent != null)
            SizedBox(
              width: 22,
              height: 32,
              child: expanded == null
                  ? null
                  : Tooltip(
                      message: expanded
                          ? l10n.libraryCollapseFolder
                          : l10n.libraryExpandFolder,
                      waitDuration: const Duration(milliseconds: 600),
                      child: InkResponse(
                        radius: 14,
                        onTap: onToggle,
                        // chevron_right mirrors itself in right-to-left text.
                        child: Icon(
                          expanded ? Icons.expand_more : Icons.chevron_right,
                          size: 18,
                          color: Colors.white54,
                        ),
                      ),
                    ),
            ),
          Icon(icon, size: 18),
        ],
      ),
      title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0)
            Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white38,
              ),
            ),
          if (onMenu != null)
            Builder(
              builder: (context) => _SmallButton(
                tooltip: l10n.moreActionsTooltip,
                icon: Icons.more_horiz,
                onPressed: () {
                  final box = context.findRenderObject()! as RenderBox;
                  onMenu(box.localToGlobal(box.size.center(Offset.zero)));
                },
              ),
            ),
        ],
      ),
      onTap: _handleTap,
    );

    Widget row = DecoratedBox(
      decoration: BoxDecoration(
        color: located
            ? accent.withValues(alpha: 0.28)
            : selected
            ? Colors.white.withValues(alpha: 0.08)
            : null,
        border: focused || located
            ? Border.all(
                color: located ? accent : Colors.white.withValues(alpha: 0.24),
              )
            : null,
      ),
      // Its own Material, so ink scrolls and clips with the row.
      child: Material(
        type: MaterialType.transparency,
        child: dimmed ? Opacity(opacity: 0.45, child: tile) : tile,
      ),
    );
    if (tooltip != null) {
      row = Tooltip(
        message: tooltip,
        waitDuration: const Duration(milliseconds: 600),
        child: row,
      );
    }
    return Semantics(
      expanded: expanded,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onSecondaryTapUp: onMenu == null
            ? null
            : (details) => onMenu(details.globalPosition),
        child: Listener(
          onPointerDown: (event) => _pointer = event.position,
          child: row,
        ),
      ),
    );
  }
}

/// One of the buttons in a section's header.
class SidebarHeaderAction {
  const SidebarHeaderAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;

  /// Null disables the button.
  final VoidCallback? onPressed;
}

class SidebarHeader extends StatelessWidget {
  const SidebarHeader({super.key, required this.label, required this.actions});

  final String label;
  final List<SidebarHeaderAction> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 4, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white54,
                letterSpacing: 0.8,
              ),
            ),
          ),
          for (final action in actions)
            _SmallButton(
              tooltip: action.tooltip,
              icon: action.icon,
              size: 18,
              onPressed: action.onPressed,
            ),
        ],
      ),
    );
  }
}

class SidebarPlaceholder extends StatelessWidget {
  const SidebarPlaceholder({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: Colors.white38),
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.size = 16,
  });

  final String tooltip;
  final IconData icon;
  final double size;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: size),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

/// The sidebar's trailing edge: drag to resize, double-click to reset.
class SidebarResizeHandle extends StatefulWidget {
  const SidebarResizeHandle({
    super.key,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required this.onReset,
  });

  static const double width = 7;

  final VoidCallback onStart;

  /// How much wider the sidebar should be than when the drag started.
  final ValueChanged<double> onUpdate;
  final VoidCallback onEnd;
  final VoidCallback onReset;

  @override
  State<SidebarResizeHandle> createState() => _SidebarResizeHandleState();
}

class _SidebarResizeHandleState extends State<SidebarResizeHandle> {
  bool _hovered = false;
  bool _dragging = false;
  double _startX = 0;

  void _end() {
    setState(() => _dragging = false);
    widget.onEnd();
  }

  @override
  Widget build(BuildContext context) {
    final active = _hovered || _dragging;
    final towardsEnd = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    return Tooltip(
      message: context.l10n.libraryResizeSidebar,
      waitDuration: const Duration(milliseconds: 600),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          dragStartBehavior: DragStartBehavior.down,
          onDoubleTap: widget.onReset,
          onHorizontalDragStart: (details) {
            _startX = details.globalPosition.dx;
            setState(() => _dragging = true);
            widget.onStart();
          },
          onHorizontalDragUpdate: (details) => widget.onUpdate(
            (details.globalPosition.dx - _startX) * towardsEnd,
          ),
          onHorizontalDragEnd: (_) => _end(),
          onHorizontalDragCancel: () {
            if (_dragging) {
              _end();
            }
          },
          child: Container(
            width: SidebarResizeHandle.width,
            alignment: AlignmentDirectional.centerEnd,
            child: SizedBox(
              width: active ? 3 : 1,
              height: double.infinity,
              child: ColoredBox(
                color: active
                    ? Theme.of(context).colorScheme.primary
                    : Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
