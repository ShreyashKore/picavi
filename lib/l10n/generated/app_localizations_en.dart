// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Picasa++';

  @override
  String get emptyStateTitle => 'Picasa++';

  @override
  String get emptyStateDescription => 'Lightweight, No frills image viewer.';

  @override
  String get openImage => 'Open image';

  @override
  String get tipsText =>
      'Tips: drag with the mouse or trackpad to pan, pinch or scroll to zoom, and use ← / → to move through the folder.';

  @override
  String get folderFallback => 'Folder';

  @override
  String viewerPosition(Object directoryName, int current, int total) {
    return '$directoryName • $current / $total';
  }

  @override
  String get folderAccessDenied =>
      'Folder access was not granted, so only the selected image can be shown.';

  @override
  String get folderAccessRequestFailed =>
      'Folder access could not be requested. Showing only the selected image.';

  @override
  String get nativeOpenViewerPrompt => 'Open viewer';

  @override
  String get nativeGrantFolderAccessPrompt => 'Grant folder access';

  @override
  String get nativeGrantFolderAccessMessage =>
      'Allow Picasa++ to read sibling images in this folder.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get defaultViewerTitle => 'Default viewer';

  @override
  String get restoreLastOpenedImageTitle =>
      'Restore last opened image on launch';

  @override
  String get restoreLastOpenedImageDescription =>
      'Reopen the last viewed image, or its folder if the image is no longer available, when Picasa++ starts without an explicit file.';

  @override
  String get showRecentFoldersTitle => 'Show recent folders on launch';

  @override
  String get showRecentFoldersDescription =>
      'List recently opened folders with image previews on the start screen.';

  @override
  String get recentFoldersTitle => 'Recent folders';

  @override
  String recentFolderImageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images',
      one: '1 image',
      zero: 'No images',
    );
    return '$_temp0';
  }

  @override
  String get recentFolderRemoveTooltip => 'Remove from recent';

  @override
  String get versionTitle => 'Version';

  @override
  String get defaultViewerActionSet => 'Set default viewer';

  @override
  String get defaultViewerActionOpenSystemSettings =>
      'Open default apps settings';

  @override
  String get defaultViewerPromptTitle =>
      'Make Picasa++ your default image viewer?';

  @override
  String get defaultViewerPromptMessage =>
      'You can open images in Picasa++ directly from Finder, File Explorer, or your file manager. You can change this later from Settings.';

  @override
  String get notNowLabel => 'Not now';

  @override
  String get defaultViewerHintTitle =>
      'Picasa++ is not the default image viewer.';

  @override
  String get defaultViewerChecking => 'Checking…';

  @override
  String get defaultViewerStatusDefault =>
      'Picasa++ is currently your default image viewer for supported formats.';

  @override
  String get defaultViewerStatusNotDefault =>
      'Picasa++ is not your default image viewer yet.';

  @override
  String get defaultViewerGuidedHelp =>
      'Your operating system will guide you through the remaining steps.';

  @override
  String get defaultViewerSetSuccess =>
      'Picasa++ is now the default image viewer for supported formats.';

  @override
  String get defaultViewerFlowOpened =>
      'System default-app settings were opened.';

  @override
  String get defaultViewerSetFailed =>
      'Picasa++ couldn\'t be set as the default viewer automatically.';

  @override
  String get defaultViewerUnsupported =>
      'Default viewer setup is not available on this platform.';

  @override
  String get zoomOutTooltip => 'Zoom out';

  @override
  String get zoomInTooltip => 'Zoom in';

  @override
  String get actualSizeTooltip => 'Actual size (1:1)';

  @override
  String get rotateLeftTooltip => 'Rotate left';

  @override
  String get rotateRightTooltip => 'Rotate right';

  @override
  String get showImageInfoTooltip => 'Show image info';

  @override
  String get hideImageInfoTooltip => 'Hide image info';

  @override
  String get previousImageTooltip => 'Previous image';

  @override
  String get nextImageTooltip => 'Next image';

  @override
  String get playSlideshowTooltip => 'Play slideshow';

  @override
  String get pauseSlideshowTooltip => 'Pause slideshow';

  @override
  String get imageLoadFailed => 'Failed to load image';

  @override
  String get unknownValue => 'Unknown';

  @override
  String get loadingValue => 'Loading…';

  @override
  String get infoImageLabel => 'Image';

  @override
  String infoImagePosition(int current, int total) {
    return '$current of $total';
  }

  @override
  String get infoTypeLabel => 'Type';

  @override
  String get infoResolutionLabel => 'Resolution';

  @override
  String get infoFileSizeLabel => 'File size';

  @override
  String get infoCapturedLabel => 'Captured';

  @override
  String get infoModifiedLabel => 'Modified';

  @override
  String get infoCameraLabel => 'Camera';

  @override
  String get infoLensLabel => 'Lens';

  @override
  String get infoFocalLengthLabel => 'Focal length';

  @override
  String get infoApertureLabel => 'Aperture';

  @override
  String get infoExposureLabel => 'Exposure';

  @override
  String get infoIsoLabel => 'ISO';

  @override
  String get sortTooltip => 'Sort images';

  @override
  String get sortByName => 'Name';

  @override
  String get sortByModified => 'Date modified';

  @override
  String get sortBySize => 'File size';

  @override
  String get sortByType => 'File type';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';

  @override
  String get keyboardShortcutsTitle => 'Keyboard shortcuts';

  @override
  String get shortcutNextPrevious => 'Next / previous image';

  @override
  String get shortcutFirstLast => 'First / last image';

  @override
  String get shortcutPlayPause => 'Play / pause slideshow';

  @override
  String get shortcutZoom => 'Zoom in / out';

  @override
  String get shortcutActualSize => 'Actual size (1:1)';

  @override
  String get shortcutFit => 'Fit to window';

  @override
  String get shortcutRotate => 'Rotate right / left';

  @override
  String get shortcutInfo => 'Show / hide image info';

  @override
  String get shortcutHelp => 'Show keyboard shortcuts';

  @override
  String get shortcutClose => 'Close Picasa++';

  @override
  String get closeLabel => 'Close';

  @override
  String get moreActionsTooltip => 'More actions';

  @override
  String get renameAction => 'Rename…';

  @override
  String get renameDialogTitle => 'Rename image';

  @override
  String get renameFieldLabel => 'File name';

  @override
  String get renameConfirm => 'Rename';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get renameErrorExists => 'A file with that name already exists.';

  @override
  String get renameErrorInvalid =>
      'That name can\'t be used. Avoid / \\ : * ? \" < > | and a leading dot.';

  @override
  String get renameErrorFailed => 'The image couldn\'t be renamed.';

  @override
  String copyToFolderAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count images to folder…',
      one: 'Copy to folder…',
    );
    return '$_temp0';
  }

  @override
  String moveToFolderAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count images to folder…',
      one: 'Move to folder…',
    );
    return '$_temp0';
  }

  @override
  String get copyHerePrompt => 'Copy here';

  @override
  String get moveHerePrompt => 'Move here';

  @override
  String get chooseDestinationMessage => 'Choose a folder for the images.';

  @override
  String get copyImageAction => 'Copy image';

  @override
  String get revealInFinderAction => 'Show in Finder';

  @override
  String get revealInExplorerAction => 'Show in File Explorer';

  @override
  String get revealInFileManagerAction => 'Show in folder';

  @override
  String get openWithAction => 'Open with…';

  @override
  String get openWithPrompt => 'Open';

  @override
  String get trashName => 'Trash';

  @override
  String get recycleBinName => 'Recycle Bin';

  @override
  String moveToTrashAction(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count images to $bin',
      one: 'Move to $bin',
    );
    return '$_temp0';
  }

  @override
  String trashConfirmTitle(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Move $count images to the $bin?',
      one: 'Move this image to the $bin?',
    );
    return '$_temp0';
  }

  @override
  String trashConfirmMessage(String bin) {
    return 'You can restore images from the $bin.';
  }

  @override
  String movedToTrashNotice(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count images to the $bin',
      one: 'Moved 1 image to the $bin',
    );
    return '$_temp0';
  }

  @override
  String trashFailedNotice(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images couldn\'t be moved to the $bin',
      one: '1 image couldn\'t be moved to the $bin',
    );
    return '$_temp0';
  }

  @override
  String copiedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count images',
      one: 'Copied 1 image',
    );
    return '$_temp0';
  }

  @override
  String movedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count images',
      one: 'Moved 1 image',
    );
    return '$_temp0';
  }

  @override
  String copyFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images couldn\'t be copied',
      one: '1 image couldn\'t be copied',
    );
    return '$_temp0';
  }

  @override
  String moveFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images couldn\'t be moved',
      one: '1 image couldn\'t be moved',
    );
    return '$_temp0';
  }

  @override
  String get imageCopiedNotice => 'Image copied to the clipboard';

  @override
  String get clipboardFailedNotice =>
      'Couldn\'t copy the image to the clipboard';

  @override
  String get revealFailedNotice => 'Couldn\'t show the image in its folder';

  @override
  String get openWithFailedNotice => 'Couldn\'t open the image in that app';

  @override
  String selectionCount(int count) {
    return '$count selected';
  }

  @override
  String get clearSelectionTooltip => 'Clear selection';

  @override
  String get shortcutRename => 'Rename image';

  @override
  String shortcutTrash(String bin) {
    return 'Move to $bin';
  }

  @override
  String get shortcutCopyImage => 'Copy image, or the selected text';

  @override
  String get shortcutSelectAll => 'Select all images';

  @override
  String get shortcutSelect => 'Add to / extend selection';

  @override
  String get shortcutEscape => 'Clear selection, leave full screen, or close';

  @override
  String get clickLabel => 'Click';

  @override
  String get slideshowSectionTitle => 'Slideshow';

  @override
  String get slideshowIntervalTitle => 'Time per image';

  @override
  String slideshowIntervalValue(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String get slideshowShuffleTitle => 'Shuffle';

  @override
  String get slideshowShuffleDescription =>
      'Show the images in a random order.';

  @override
  String get slideshowLoopTitle => 'Loop';

  @override
  String get slideshowLoopDescription => 'Start over after the last image.';

  @override
  String get slideshowFullScreenTitle => 'Full screen during slideshow';

  @override
  String get slideshowFullScreenDescription =>
      'Switch to full screen when a slideshow starts.';

  @override
  String get enterFullScreenTooltip => 'Full screen';

  @override
  String get exitFullScreenTooltip => 'Exit full screen';

  @override
  String get fillWindowTooltip => 'Fill window';

  @override
  String get fitWindowTooltip => 'Fit to window';

  @override
  String get shortcutFullScreen => 'Full screen on / off';

  @override
  String get shortcutFitFill => 'Fit / fill window';

  @override
  String get dropToOpen => 'Drop to open';

  @override
  String get rotationSavedNotice => 'Rotation saved';

  @override
  String get undoAction => 'Undo';

  @override
  String rotationUnsupportedNotice(String format) {
    return 'Rotation can\'t be saved for $format images yet';
  }

  @override
  String get rotationSaveFailedNotice =>
      'Couldn\'t save the rotation. The original file is unchanged.';

  @override
  String get editImageTooltip => 'Edit image';

  @override
  String get editUnavailableTooltip => 'This file type can\'t be edited';

  @override
  String get shortcutEdit => 'Edit image';

  @override
  String get editorTabFixes => 'Basic fixes';

  @override
  String get editorTabTuning => 'Tuning';

  @override
  String get editorTabEffects => 'Effects';

  @override
  String get editorCrop => 'Crop';

  @override
  String get editorStraighten => 'Straighten';

  @override
  String get editorRedEye => 'Red-eye';

  @override
  String get editorFeelingLucky => 'I\'m Feeling Lucky';

  @override
  String get editorAutoContrast => 'Auto contrast';

  @override
  String get editorAutoColor => 'Auto color';

  @override
  String get editorTuneFillLight => 'Fill light';

  @override
  String get editorTuneHighlights => 'Highlights';

  @override
  String get editorTuneShadows => 'Shadows';

  @override
  String get editorTuneTemperature => 'Color temperature';

  @override
  String get editorApply => 'Apply';

  @override
  String get editorReset => 'Reset';

  @override
  String get editorClear => 'Clear';

  @override
  String get editorStrength => 'Strength';

  @override
  String get effectBlackAndWhite => 'Black & white';

  @override
  String get effectSepia => 'Sepia';

  @override
  String get effectWarmify => 'Warmify';

  @override
  String get effectSaturation => 'Saturation';

  @override
  String get effectSharpen => 'Sharpen';

  @override
  String get effectSoftFocus => 'Soft focus';

  @override
  String get effectGlow => 'Glow';

  @override
  String get effectFilmGrain => 'Film grain';

  @override
  String get effectVignette => 'Vignette';

  @override
  String get editorCropHint =>
      'Drag the frame or its corners to choose what to keep.';

  @override
  String get editorCropSwapOrientation => 'Portrait / landscape';

  @override
  String get editorCropFree => 'Free';

  @override
  String get editorCropOriginal => 'Original';

  @override
  String get editorCropSquare => 'Square';

  @override
  String get editorCrop4x6 => '4 × 6';

  @override
  String get editorCrop5x7 => '5 × 7';

  @override
  String get editorCrop8x10 => '8 × 10';

  @override
  String get editorCrop16x9 => '16:9';

  @override
  String get editorStraightenHint =>
      'Move the slider until the horizon lines up with the grid.';

  @override
  String editorDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get editorRedEyeHint =>
      'Click the centre of each red eye. Change the size first if the circle is too small or too big.';

  @override
  String get editorRedEyeSize => 'Size';

  @override
  String get editorUndo => 'Undo';

  @override
  String get editorRedo => 'Redo';

  @override
  String get editorRevert => 'Revert';

  @override
  String get editorExport => 'Export…';

  @override
  String get editorDone => 'Done';

  @override
  String get editorLoadFailed => 'This image can\'t be opened for editing.';

  @override
  String get editorSaveFailed =>
      'Couldn\'t save your edits in this folder. They\'ll be lost when you close Picasa++.';

  @override
  String editorExported(String name) {
    return 'Saved a copy as $name';
  }

  @override
  String get editorExportFailed => 'Couldn\'t export the image';

  @override
  String exportDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export $count images',
      one: 'Export image',
    );
    return '$_temp0';
  }

  @override
  String get exportDialogDescription =>
      'Edited copies are saved as new files. Your originals are never changed.';

  @override
  String get exportFormatLabel => 'Format';

  @override
  String get exportFormatJpeg => 'JPEG';

  @override
  String get exportFormatPng => 'PNG';

  @override
  String get exportSizeLabel => 'Size';

  @override
  String get exportSizeOriginal => 'Full size';

  @override
  String exportSizePixels(int size) {
    return '$size px on the long side';
  }

  @override
  String exportQualityLabel(int quality) {
    return 'Quality: $quality';
  }

  @override
  String get exportChooseFolder => 'Choose folder…';

  @override
  String exportAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Export $count images…',
      one: 'Export…',
    );
    return '$_temp0';
  }

  @override
  String exportedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Exported $count images',
      one: 'Exported 1 image',
    );
    return '$_temp0';
  }

  @override
  String exportFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images couldn\'t be exported',
      one: '1 image couldn\'t be exported',
    );
    return '$_temp0';
  }

  @override
  String quickFixMenu(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quick fix $count images',
      one: 'Quick fix',
    );
    return '$_temp0';
  }

  @override
  String get removeEditsAction => 'Remove edits';

  @override
  String quickFixAppliedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Edited $count images',
      one: 'Edited 1 image',
    );
    return '$_temp0';
  }

  @override
  String quickFixFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images couldn\'t be edited',
      one: '1 image couldn\'t be edited',
    );
    return '$_temp0';
  }

  @override
  String editsRemovedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed the edits from $count images',
      one: 'Removed the edits from 1 image',
    );
    return '$_temp0';
  }

  @override
  String get editedBadgeTooltip => 'Edited';

  @override
  String get starTooltip => 'Star (S)';

  @override
  String get unstarTooltip => 'Remove star (S)';

  @override
  String get starredBadgeTooltip => 'Starred';

  @override
  String get shortcutStar => 'Star / remove star';

  @override
  String get captionTagsAction => 'Caption and tags…';

  @override
  String get captionTagsTitle => 'Caption and tags';

  @override
  String get captionLabel => 'Caption';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get tagsHint => 'Separate tags with commas';

  @override
  String get saveLabel => 'Save';

  @override
  String hideFromLibraryAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hide $count images from library',
      one: 'Hide from library',
    );
    return '$_temp0';
  }

  @override
  String showInLibraryAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count images in library',
      one: 'Show in library',
    );
    return '$_temp0';
  }

  @override
  String get photoInfoSaveFailedNotice =>
      'Couldn\'t save the star, caption or tags in this folder';

  @override
  String get libraryTitle => 'Library';

  @override
  String get shortcutLibrary => 'Open the library';

  @override
  String get libraryAllPhotos => 'All photos';

  @override
  String get libraryStarred => 'Starred';

  @override
  String get libraryAlbums => 'Albums';

  @override
  String get libraryFolders => 'Folders';

  @override
  String get libraryNoAlbums => 'No albums yet';

  @override
  String get libraryNewAlbum => 'New album';

  @override
  String get libraryAlbumName => 'Album name';

  @override
  String get libraryCreate => 'Create';

  @override
  String get libraryRenameAlbum => 'Rename album';

  @override
  String get libraryDeleteAlbum => 'Delete album';

  @override
  String libraryDeleteAlbumTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get libraryDeleteAlbumMessage =>
      'The photos in it stay where they are; only the album goes.';

  @override
  String libraryAlbumCreated(String name) {
    return 'Created album “$name”';
  }

  @override
  String get libraryAddToAlbum => 'Add to album';

  @override
  String get libraryRemoveFromAlbum => 'Remove from album';

  @override
  String libraryAddedToAlbum(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count photos to the album',
      one: 'Added 1 photo to the album',
    );
    return '$_temp0';
  }

  @override
  String libraryRemovedFromAlbum(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count photos from the album',
      one: 'Removed 1 photo from the album',
    );
    return '$_temp0';
  }

  @override
  String get libraryAddFolder => 'Add folder…';

  @override
  String get libraryRemoveFolder => 'Remove from library';

  @override
  String get libraryRemoveFolderTitle => 'Remove this folder from the library?';

  @override
  String libraryRemoveFolderMessage(String path) {
    return 'Picasa++ will stop showing photos from $path. Nothing on disk is changed.';
  }

  @override
  String get libraryHideFolder => 'Hide folder';

  @override
  String get libraryShowFolder => 'Show folder';

  @override
  String get libraryRevealFolder => 'Show in file manager';

  @override
  String get libraryShowHidden => 'Show hidden photos';

  @override
  String get libraryHideHidden => 'Don\'t show hidden photos';

  @override
  String get libraryRescan => 'Scan folders again';

  @override
  String get libraryThumbnailSize => 'Thumbnail size';

  @override
  String get librarySearchHint => 'Search names, captions, tags, dates…';

  @override
  String get libraryClearSearch => 'Clear search';

  @override
  String get libraryEmptyTitle => 'Build your photo library';

  @override
  String get libraryEmptyMessage =>
      'Add the folders where you keep photos. Picasa++ finds every photo inside them, sorts them by month, and keeps the list up to date. Your files stay where they are.';

  @override
  String libraryScanning(int count) {
    return 'Looking for photos… $count found';
  }

  @override
  String get libraryNoMatches => 'No photos match your search';

  @override
  String get libraryNothingHere => 'No photos here';

  @override
  String libraryPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get libraryStar => 'Star';

  @override
  String get libraryUnstar => 'Remove star';

  @override
  String get duplicatesTitle => 'Find duplicates';

  @override
  String get duplicatesSearching => 'Comparing photos…';

  @override
  String get duplicatesNone => 'No duplicate photos found';

  @override
  String duplicatesSummary(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sets of identical photos. Keep one copy of each and move the others to the $bin.',
      one:
          '1 set of identical photos. Keep one copy and move the others to the $bin.',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesKeepOnly => 'Keep only this';

  @override
  String get libraryPickFolderMessage =>
      'Choose a folder that holds photos. Its sub-folders are included.';

  @override
  String get libraryOpenFailed => 'Couldn\'t open the library';

  @override
  String shareAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Share $count images…',
      one: 'Share…',
    );
    return '$_temp0';
  }

  @override
  String get shareFailedNotice => 'Couldn\'t open the share menu';

  @override
  String get importTitle => 'Import photos';

  @override
  String get importDevices => 'Cameras and cards';

  @override
  String get importRefreshDevices => 'Look for cameras and cards';

  @override
  String get importNoDevices =>
      'None connected. Plug in a camera or insert a memory card.';

  @override
  String get importFromFolder => 'From a folder…';

  @override
  String get importChooseSource =>
      'Choose a camera, card or folder on the left. Photos are copied into dated folders; nothing on the card is changed.';

  @override
  String importDestination(String folder) {
    return 'Into $folder / year / date';
  }

  @override
  String get importChangeDestination => 'Change…';

  @override
  String get importNothingFound => 'No photos found here';

  @override
  String get importAlreadyImported => 'Imported';

  @override
  String importSelectedCount(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String get importSelectNew => 'Select new';

  @override
  String get importSelectNone => 'Select none';

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count photos',
      one: 'Import 1 photo',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total) {
    return 'Copying $done of $total…';
  }

  @override
  String importDone(int copied, int skipped, int failed) {
    return 'Imported $copied, skipped $skipped already there, $failed failed';
  }

  @override
  String get collageAction => 'Make a collage…';

  @override
  String get collageButton => 'Collage…';

  @override
  String collageTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Collage of $count photos',
      one: 'Collage of 1 photo',
    );
    return '$_temp0';
  }

  @override
  String get collageMosaic => 'Mosaic';

  @override
  String get collageGrid => 'Grid';

  @override
  String get collageContactSheet => 'Contact sheet';

  @override
  String get collageHint =>
      'Mosaic keeps each photo whole; grid crops them to equal cells.';

  @override
  String get collageContactSheetHint =>
      'A4 pages of 35 thumbnails with their file names, ready to print.';

  @override
  String get collageSpacing => 'Spacing';

  @override
  String get collageBackground => 'Background';

  @override
  String get collageWhite => 'White';

  @override
  String get collageBlack => 'Black';

  @override
  String get collageCharcoal => 'Charcoal';

  @override
  String collageSizeWide(int width, int height) {
    return 'Widescreen ($width × $height)';
  }

  @override
  String collageSizeLarge(int width, int height) {
    return 'Large 3:2 ($width × $height)';
  }

  @override
  String collageSizeSquare(int width, int height) {
    return 'Square ($width × $height)';
  }

  @override
  String collageSizePortrait(int width, int height) {
    return 'Portrait 2:3 ($width × $height)';
  }

  @override
  String get collageWorking => 'Making the collage…';

  @override
  String collageSaved(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saved $count pages, starting with $name',
      one: 'Saved $name',
    );
    return '$_temp0';
  }

  @override
  String get collageFailed => 'Couldn\'t make the collage';

  @override
  String get collageFileName => 'Collage';

  @override
  String get contactSheetFileName => 'Contact sheet';

  @override
  String get placesTitle => 'Places';

  @override
  String get placesEmpty =>
      'No photos with a location yet. Phone photos usually have one; for others, select them and choose Set location.';

  @override
  String get placesSetLocation => 'Set location…';

  @override
  String get placesPickHint =>
      'Click the map where the photos were taken. Scroll to zoom, drag to move. The photo files are not changed.';

  @override
  String get placesNoPointYet => 'No place chosen yet';

  @override
  String get placesRemoveLocation => 'Remove location';

  @override
  String printAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Print $count images…',
      one: 'Print…',
    );
    return '$_temp0';
  }

  @override
  String printTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Print $count photos',
      one: 'Print 1 photo',
    );
    return '$_temp0';
  }

  @override
  String get printPerPage => 'Photos per page';

  @override
  String get printHint =>
      'Photos are fitted to their space without cropping, with your edits applied. Paper size and orientation are chosen in the next window.';

  @override
  String get printContinue => 'Continue…';

  @override
  String get printPreparing => 'Preparing photos for printing…';

  @override
  String printJobName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Picasa++ photos ($count)',
      one: 'Picasa++ photo',
    );
    return '$_temp0';
  }

  @override
  String get printFailed => 'Couldn\'t print these photos';

  @override
  String get liveTextCopy => 'Copy Text';

  @override
  String get liveTextSelectAll => 'Select All Text';

  @override
  String get liveTextCopiedNotice => 'Text copied to the clipboard';

  @override
  String get liveTextSettingTitle => 'Select text in images';

  @override
  String get liveTextSettingDescription =>
      'Hover over text in a photo to select and copy it. Text is recognized on this Mac, nothing is uploaded.';

  @override
  String get peopleTitle => 'People';

  @override
  String get peopleUnavailable => 'Finding faces needs macOS for now.';

  @override
  String peopleScanning(int done, int total) {
    return 'Looking for faces… $done of $total photos';
  }

  @override
  String peopleSummary(int people, int faces) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people people',
      one: '1 person',
      zero: 'No one named yet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      faces,
      locale: localeName,
      other: '$faces unnamed faces',
      one: '1 unnamed face',
      zero: 'no unnamed faces',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get peoplePrivacy =>
      'Faces are found on this Mac; nothing is uploaded.';

  @override
  String get peopleLookingForFaces => 'Looking for faces in your photos…';

  @override
  String get peopleNoFaces => 'No faces found in the library';

  @override
  String get peopleNamed => 'People';

  @override
  String get peopleUnnamed => 'Unnamed faces';

  @override
  String get peopleUnnamedHint =>
      'Faces that look alike are grouped. Name a group, or click faces to pick just those first. Groups are guesses — check before naming.';

  @override
  String peopleShowMore(int count) {
    return 'Show more ($count more groups)';
  }

  @override
  String get peopleFace => 'Face';

  @override
  String peopleFaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count faces',
      one: '1 face',
    );
    return '$_temp0';
  }

  @override
  String peopleFacesPicked(int picked, int count) {
    return '$picked of $count picked';
  }

  @override
  String get peopleName => 'Name…';

  @override
  String get peopleIgnore => 'Ignore';

  @override
  String peopleWhoIsThis(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Who are these $count faces?',
      one: 'Who is this?',
    );
    return '$_temp0';
  }

  @override
  String get peopleNameLabel => 'Name';

  @override
  String get peopleBack => 'All people';

  @override
  String get peopleRename => 'Rename';

  @override
  String get peopleForget => 'Forget name';

  @override
  String peopleForgetTitle(String name) {
    return 'Forget “$name”?';
  }

  @override
  String get peopleForgetMessage =>
      'Their faces go back to Unnamed faces. Photos are not changed.';

  @override
  String peopleIsThis(String name) {
    return 'Is this $name?';
  }

  @override
  String get peopleYes => 'Yes';

  @override
  String get peopleNo => 'No';

  @override
  String get menuFile => 'File';

  @override
  String get menuEdit => 'Edit';

  @override
  String get menuView => 'View';

  @override
  String get menuImage => 'Image';

  @override
  String get menuGo => 'Go';

  @override
  String get menuWindow => 'Window';

  @override
  String get menuHelp => 'Help';

  @override
  String get menuSettings => 'Settings…';

  @override
  String get menuOpen => 'Open…';

  @override
  String get menuCopy => 'Copy';

  @override
  String get menuSelectAll => 'Select All';

  @override
  String get menuCloseWindow => 'Close Window';

  @override
  String get menuEditImage => 'Edit…';

  @override
  String get menuFirstImage => 'First Image';

  @override
  String get menuLastImage => 'Last Image';

  @override
  String get menuZoomToFit => 'Zoom to Fit';

  @override
  String get thumbnailCacheTitle => 'Thumbnail cache';

  @override
  String thumbnailCacheDescription(String size) {
    return '$size on disk. Keeps the library quick to scroll.';
  }

  @override
  String get thumbnailCacheEmpty => 'No thumbnails stored';

  @override
  String get thumbnailCacheCalculating => 'Calculating size…';

  @override
  String get thumbnailCacheClear => 'Clear…';

  @override
  String get thumbnailCacheClearTitle => 'Clear the thumbnail cache?';

  @override
  String thumbnailCacheClearMessage(String size) {
    return 'This frees $size. Thumbnails will be regenerated as you browse, so the library may be slower at first. Your photos, edits and albums aren\'t affected.';
  }

  @override
  String get thumbnailCacheClearConfirm => 'Clear';

  @override
  String get thumbnailCacheCleared => 'Thumbnail cache cleared';

  @override
  String get thumbnailCacheClearFailed => 'Couldn\'t clear the thumbnail cache';

  @override
  String get libraryExpandFolder => 'Expand';

  @override
  String get libraryCollapseFolder => 'Collapse';

  @override
  String get libraryExpandAll => 'Expand all';

  @override
  String get libraryCollapseAll => 'Collapse all';

  @override
  String get libraryLocateOpenFolder => 'Show the open folder in the list';

  @override
  String get libraryResizeSidebar => 'Drag to resize, double-click to reset';

  @override
  String get libraryOpenPhoto => 'Open in viewer';
}
