import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n_extensions.dart';
import 'viewer_actions_menu.dart';

/// What the macOS menu bar can do. A null callback disables its item.
///
/// Keep the ⌘ shortcuts in sync with `keyboard_shortcuts_dialog.dart`.
class ViewerMenuActions {
  const ViewerMenuActions({
    this.onOpen,
    this.onSettings,
    this.onLibrary,
    this.onCloseWindow,
    this.onCopy,
    this.onSelectAll,
    this.onZoomIn,
    this.onZoomOut,
    this.onActualSize,
    this.onZoomToFit,
    this.onToggleInfo,
    this.onToggleSlideshow,
    this.onRotateRight,
    this.onRotateLeft,
    this.onToggleStar,
    this.onFileAction,
    this.onNext,
    this.onPrevious,
    this.onFirst,
    this.onLast,
    this.onShowShortcuts,
    this.hasEdits = false,
    this.canEdit = false,
    this.canShare = false,
    this.isStarred = false,
    this.isInfoShown = false,
    this.isPlaying = false,
    this.targetCount = 1,
  });

  final VoidCallback? onOpen;
  final VoidCallback? onSettings;
  final VoidCallback? onLibrary;
  final VoidCallback? onCloseWindow;
  final VoidCallback? onCopy;
  final VoidCallback? onSelectAll;
  final VoidCallback? onZoomIn;
  final VoidCallback? onZoomOut;
  final VoidCallback? onActualSize;
  final VoidCallback? onZoomToFit;
  final VoidCallback? onToggleInfo;
  final VoidCallback? onToggleSlideshow;
  final VoidCallback? onRotateRight;
  final VoidCallback? onRotateLeft;
  final VoidCallback? onToggleStar;

  /// Runs a file action on the current image or selection. Null disables
  /// every item that acts on an image.
  final ValueChanged<ViewerFileAction>? onFileAction;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onFirst;
  final VoidCallback? onLast;
  final VoidCallback? onShowShortcuts;

  final bool hasEdits;
  final bool canEdit;
  final bool canShare;
  final bool isStarred;
  final bool isInfoShown;
  final bool isPlaying;

  /// How many images the file actions apply to (for plural labels).
  final int targetCount;
}

/// The native macOS menu bar. Only one [PlatformMenuBar] may be in the tree.
class ViewerMenuBar extends StatelessWidget {
  const ViewerMenuBar({super.key, required this.actions, required this.child});

  final ViewerMenuActions actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = actions;
    final fileAction = a.onFileAction;

    VoidCallback? file(ViewerFileAction action, {bool enabled = true}) =>
        fileAction == null || !enabled ? null : () => fileAction(action);

    PlatformMenuItem item(
      String label,
      VoidCallback? onSelected, [
      MenuSerializableShortcut? shortcut,
    ]) => PlatformMenuItem(
      label: label,
      onSelected: onSelected,
      shortcut: shortcut,
    );

    // Provided items only exist on macOS; skip them elsewhere (and in tests).
    List<PlatformMenuItem> provided(List<PlatformProvidedMenuItemType> types) {
      final members = <PlatformMenuItem>[
        for (final type in types)
          if (PlatformProvidedMenuItem.hasMenu(type))
            PlatformProvidedMenuItem(type: type),
      ];
      return members.isEmpty
          ? const []
          : [PlatformMenuItemGroup(members: members)];
    }

    const meta = true;
    SingleActivator cmd(LogicalKeyboardKey key, {bool shift = false}) =>
        SingleActivator(key, meta: meta, shift: shift);

    final trashName = trashNameFor(l10n);
    final count = a.targetCount;

    return PlatformMenuBar(
      menus: [
        PlatformMenu(
          label: l10n.appTitle,
          menus: [
            ...provided([PlatformProvidedMenuItemType.about]),
            PlatformMenuItemGroup(
              members: [
                item(
                  l10n.menuSettings,
                  a.onSettings,
                  cmd(LogicalKeyboardKey.comma),
                ),
              ],
            ),
            ...provided([PlatformProvidedMenuItemType.servicesSubmenu]),
            ...provided([
              PlatformProvidedMenuItemType.hide,
              PlatformProvidedMenuItemType.hideOtherApplications,
              PlatformProvidedMenuItemType.showAllApplications,
            ]),
            ...provided([PlatformProvidedMenuItemType.quit]),
          ],
        ),
        PlatformMenu(
          label: l10n.menuFile,
          menus: [
            PlatformMenuItemGroup(
              members: [
                item(l10n.menuOpen, a.onOpen, cmd(LogicalKeyboardKey.keyO)),
                item(
                  l10n.libraryTitle,
                  a.onLibrary,
                  cmd(LogicalKeyboardKey.keyL, shift: true),
                ),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                item(l10n.renameAction, file(ViewerFileAction.rename)),
                item(
                  revealLabelFor(l10n),
                  file(ViewerFileAction.reveal),
                  cmd(LogicalKeyboardKey.keyR, shift: true),
                ),
                if (a.canShare)
                  item(l10n.shareAction(count), file(ViewerFileAction.share)),
                item(l10n.openWithAction, file(ViewerFileAction.openWith)),
                item(
                  l10n.exportAction(count),
                  file(ViewerFileAction.export),
                  cmd(LogicalKeyboardKey.keyE, shift: true),
                ),
                item(
                  l10n.printAction(count),
                  file(ViewerFileAction.print),
                  cmd(LogicalKeyboardKey.keyP),
                ),
                item(l10n.collageAction, file(ViewerFileAction.collage)),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                item(
                  l10n.moveToTrashAction(count, trashName),
                  file(ViewerFileAction.moveToTrash),
                  cmd(LogicalKeyboardKey.backspace),
                ),
                item(
                  l10n.menuCloseWindow,
                  a.onCloseWindow,
                  cmd(LogicalKeyboardKey.keyW),
                ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: l10n.menuEdit,
          menus: [
            PlatformMenuItemGroup(
              members: [
                item(l10n.menuCopy, a.onCopy, cmd(LogicalKeyboardKey.keyC)),
                item(
                  l10n.menuSelectAll,
                  a.onSelectAll,
                  cmd(LogicalKeyboardKey.keyA),
                ),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: l10n.menuView,
          menus: [
            PlatformMenuItemGroup(
              members: [
                item(
                  l10n.zoomInTooltip,
                  a.onZoomIn,
                  const CharacterActivator('+', meta: meta),
                ),
                item(
                  l10n.zoomOutTooltip,
                  a.onZoomOut,
                  cmd(LogicalKeyboardKey.minus),
                ),
                item(
                  l10n.actualSizeTooltip,
                  a.onActualSize,
                  cmd(LogicalKeyboardKey.digit0),
                ),
                item(
                  l10n.menuZoomToFit,
                  a.onZoomToFit,
                  cmd(LogicalKeyboardKey.digit9),
                ),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                item(
                  a.isInfoShown
                      ? l10n.hideImageInfoTooltip
                      : l10n.showImageInfoTooltip,
                  a.onToggleInfo,
                  cmd(LogicalKeyboardKey.keyI),
                ),
                item(
                  a.isPlaying
                      ? l10n.pauseSlideshowTooltip
                      : l10n.playSlideshowTooltip,
                  a.onToggleSlideshow,
                ),
              ],
            ),
            ...provided([PlatformProvidedMenuItemType.toggleFullScreen]),
          ],
        ),
        PlatformMenu(
          label: l10n.menuImage,
          menus: [
            PlatformMenuItemGroup(
              members: [
                item(
                  l10n.rotateRightTooltip,
                  a.onRotateRight,
                  cmd(LogicalKeyboardKey.keyR),
                ),
                item(
                  l10n.rotateLeftTooltip,
                  a.onRotateLeft,
                  cmd(LogicalKeyboardKey.keyL),
                ),
                item(
                  a.isStarred ? l10n.libraryUnstar : l10n.libraryStar,
                  a.onToggleStar,
                ),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                item(
                  l10n.menuEditImage,
                  file(ViewerFileAction.edit, enabled: a.canEdit),
                  cmd(LogicalKeyboardKey.keyE),
                ),
                item(
                  l10n.captionTagsAction,
                  file(ViewerFileAction.captionTags),
                ),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                item(
                  l10n.editorFeelingLucky,
                  file(ViewerFileAction.feelingLucky),
                ),
                item(
                  l10n.editorAutoContrast,
                  file(ViewerFileAction.autoContrast),
                ),
                item(l10n.editorAutoColor, file(ViewerFileAction.autoColor)),
                item(
                  l10n.effectBlackAndWhite,
                  file(ViewerFileAction.blackAndWhite),
                ),
                item(l10n.effectSepia, file(ViewerFileAction.sepia)),
                item(
                  l10n.removeEditsAction,
                  file(ViewerFileAction.removeEdits, enabled: a.hasEdits),
                ),
              ],
            ),
          ],
        ),
        // No shortcuts here: the arrow, Home and End keys are handled by the
        // viewer itself, and a menu key equivalent would also swallow them
        // from text fields.
        PlatformMenu(
          label: l10n.menuGo,
          menus: [
            PlatformMenuItemGroup(
              members: [
                item(l10n.nextImageTooltip, a.onNext),
                item(l10n.previousImageTooltip, a.onPrevious),
              ],
            ),
            PlatformMenuItemGroup(
              members: [
                item(l10n.menuFirstImage, a.onFirst),
                item(l10n.menuLastImage, a.onLast),
              ],
            ),
          ],
        ),
        PlatformMenu(
          label: l10n.menuWindow,
          menus: [
            ...provided([
              PlatformProvidedMenuItemType.minimizeWindow,
              PlatformProvidedMenuItemType.zoomWindow,
            ]),
            ...provided([PlatformProvidedMenuItemType.arrangeWindowsInFront]),
          ],
        ),
        PlatformMenu(
          label: l10n.menuHelp,
          menus: [
            PlatformMenuItemGroup(
              members: [item(l10n.keyboardShortcutsTitle, a.onShowShortcuts)],
            ),
          ],
        ),
      ],
      child: child,
    );
  }
}
