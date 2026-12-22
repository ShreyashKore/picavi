import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../viewer/presentation/widgets/viewer_actions_menu.dart'
    show revealLabelFor, trashNameFor;
import '../../domain/entities/catalog_image.dart';

/// What can be done with photos in the library, from the selection bar or
/// a photo's context menu. In menu order.
enum PhotoAction {
  open,
  star,
  addToAlbum,
  setLocation,
  print,
  collage,
  share,
  removeFromAlbum,
  hide,
  reveal,
  moveToTrash,
}

/// The actions that apply to [photos], with their labels and icons.
class PhotoActions {
  PhotoActions(
    this.photos, {
    required this.canShare,
    this.inAlbum = false,
    this.canOrganize = true,
  });

  final List<CatalogImage> photos;

  /// The platform has a share menu.
  final bool canShare;

  /// The photos are shown as part of an album.
  final bool inAlbum;

  /// The photos are the library's selection, so they can be starred,
  /// hidden, put in albums and placed on the map.
  final bool canOrganize;

  /// Shown in the context menu only; the selection bar has the rest.
  static const Set<PhotoAction> _menuOnly = {
    PhotoAction.open,
    PhotoAction.reveal,
    PhotoAction.moveToTrash,
  };

  late final bool allStarred = photos.every((image) => image.info.starred);
  late final bool allHidden = photos.every((image) => image.info.hidden);

  List<PhotoAction> get forMenu =>
      PhotoAction.values.where(_isAvailable).toList();

  List<PhotoAction> get forBar =>
      forMenu.where((action) => !_menuOnly.contains(action)).toList();

  bool _isAvailable(PhotoAction action) => switch (action) {
    PhotoAction.open || PhotoAction.reveal => photos.length == 1,
    PhotoAction.star ||
    PhotoAction.addToAlbum ||
    PhotoAction.setLocation ||
    PhotoAction.hide => canOrganize,
    PhotoAction.removeFromAlbum => canOrganize && inAlbum,
    PhotoAction.collage => photos.length > 1,
    PhotoAction.share => canShare,
    PhotoAction.print || PhotoAction.moveToTrash => true,
  };

  String label(AppLocalizations l10n, PhotoAction action) {
    final count = photos.length;
    return switch (action) {
      PhotoAction.open => l10n.libraryOpenPhoto,
      PhotoAction.star => allStarred ? l10n.libraryUnstar : l10n.libraryStar,
      PhotoAction.addToAlbum => l10n.libraryAddToAlbum,
      PhotoAction.setLocation => l10n.placesSetLocation,
      PhotoAction.print => l10n.printAction(count),
      PhotoAction.collage => l10n.collageButton,
      PhotoAction.share => l10n.shareAction(count),
      PhotoAction.removeFromAlbum => l10n.libraryRemoveFromAlbum,
      PhotoAction.hide =>
        allHidden
            ? l10n.showInLibraryAction(count)
            : l10n.hideFromLibraryAction(count),
      PhotoAction.reveal => revealLabelFor(l10n),
      PhotoAction.moveToTrash => l10n.moveToTrashAction(
        count,
        trashNameFor(l10n),
      ),
    };
  }

  IconData icon(PhotoAction action) => switch (action) {
    PhotoAction.open => Icons.open_in_full_rounded,
    PhotoAction.star =>
      allStarred ? Icons.star_rounded : Icons.star_outline_rounded,
    PhotoAction.addToAlbum => Icons.collections_bookmark_outlined,
    PhotoAction.setLocation => Icons.add_location_alt_outlined,
    PhotoAction.print => Icons.print_outlined,
    PhotoAction.collage => Icons.dashboard_outlined,
    PhotoAction.share => Icons.share_outlined,
    PhotoAction.removeFromAlbum => Icons.remove_circle_outline,
    PhotoAction.hide =>
      allHidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
    PhotoAction.reveal => Icons.folder_open_outlined,
    PhotoAction.moveToTrash => Icons.delete_outline_rounded,
  };

  List<PopupMenuEntry<PhotoAction>> menuItems(AppLocalizations l10n) => [
    for (final action in forMenu) ...[
      if (action == PhotoAction.moveToTrash) const PopupMenuDivider(),
      PopupMenuItem(
        value: action,
        child: Row(
          children: [
            Icon(icon(action), size: 18),
            const SizedBox(width: 12),
            Flexible(child: Text(label(l10n, action))),
          ],
        ),
      ),
    ],
  ];
}

/// The value of "New album" in [albumMenuItems]; the others are album ids.
const int newAlbumChoice = -1;

List<PopupMenuEntry<int>> albumMenuItems(
  AppLocalizations l10n,
  List<Album> albums,
) => [
  for (final album in albums)
    PopupMenuItem(value: album.id, child: Text(album.name)),
  if (albums.isNotEmpty) const PopupMenuDivider(),
  PopupMenuItem(value: newAlbumChoice, child: Text(l10n.libraryNewAlbum)),
];

/// Opens a menu with its corner at [globalPosition]. Returns the choice, or
/// null if dismissed.
Future<T?> showMenuAt<T>(
  BuildContext context,
  Offset globalPosition,
  List<PopupMenuEntry<T>> items,
) {
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final point = overlay.globalToLocal(globalPosition);
  return showMenu<T>(
    context: context,
    position: RelativeRect.fromRect(
      point & Size.zero,
      Offset.zero & overlay.size,
    ),
    items: items,
  );
}
