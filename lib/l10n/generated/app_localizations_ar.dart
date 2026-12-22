// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Picasa++';

  @override
  String get emptyStateTitle => 'Picasa++';

  @override
  String get emptyStateDescription => 'عارض صور خفيف وبسيط بلا تعقيد.';

  @override
  String get openImage => 'افتح صورة';

  @override
  String get tipsText =>
      'نصائح: اسحب بالماوس أو لوحة اللمس للتحريك، واستخدم القرص أو الإيماءة للتكبير، واستعمل ← / → للتنقل داخل المجلد.';

  @override
  String get folderFallback => 'المجلد';

  @override
  String viewerPosition(Object directoryName, int current, int total) {
    return '$directoryName • $current / $total';
  }

  @override
  String get folderAccessDenied =>
      'لم يتم منح إذن الوصول إلى المجلد، لذلك يمكن عرض الصورة المحددة فقط.';

  @override
  String get folderAccessRequestFailed =>
      'تعذر طلب إذن الوصول إلى المجلد. سيتم عرض الصورة المحددة فقط.';

  @override
  String get nativeOpenViewerPrompt => 'افتح العارض';

  @override
  String get nativeGrantFolderAccessPrompt => 'امنح إذن الوصول إلى المجلد';

  @override
  String get nativeGrantFolderAccessMessage =>
      'اسمح لـ Picasa++ بقراءة الصور المجاورة داخل هذا المجلد.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get defaultViewerTitle => 'العارض الافتراضي';

  @override
  String get restoreLastOpenedImageTitle =>
      'استعادة آخر صورة تم فتحها عند التشغيل';

  @override
  String get restoreLastOpenedImageDescription =>
      'أعد فتح آخر صورة تمت مشاهدتها، أو مجلدها إذا لم تعد الصورة متاحة، عندما يبدأ Picasa++ بدون ملف محدد صراحةً.';

  @override
  String get showRecentFoldersTitle => 'إظهار المجلدات الأخيرة عند التشغيل';

  @override
  String get showRecentFoldersDescription =>
      'اعرض في شاشة البداية المجلدات التي فُتحت مؤخرًا مع معاينات للصور.';

  @override
  String get recentFoldersTitle => 'المجلدات الأخيرة';

  @override
  String recentFolderImageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور',
      one: 'صورة واحدة',
      zero: 'لا توجد صور',
    );
    return '$_temp0';
  }

  @override
  String get recentFolderRemoveTooltip => 'إزالة من الأخيرة';

  @override
  String get versionTitle => 'الإصدار';

  @override
  String get defaultViewerActionSet => 'تعيين كعارض افتراضي';

  @override
  String get defaultViewerActionOpenSystemSettings =>
      'افتح إعدادات التطبيقات الافتراضية';

  @override
  String get defaultViewerPromptTitle =>
      'هل تريد جعل Picasa++ عارض الصور الافتراضي؟';

  @override
  String get defaultViewerPromptMessage =>
      'يمكنك فتح الصور في Picasa++ مباشرةً من Finder أو File Explorer أو مدير الملفات لديك. ويمكنك تغيير ذلك لاحقًا من الإعدادات.';

  @override
  String get notNowLabel => 'ليس الآن';

  @override
  String get defaultViewerHintTitle => 'Picasa++ ليس عارض الصور الافتراضي.';

  @override
  String get defaultViewerChecking => 'جارٍ التحقق…';

  @override
  String get defaultViewerStatusDefault =>
      'Picasa++ هو حاليًا عارض الصور الافتراضي للتنسيقات المدعومة.';

  @override
  String get defaultViewerStatusNotDefault =>
      'Picasa++ ليس عارض الصور الافتراضي لديك بعد.';

  @override
  String get defaultViewerGuidedHelp =>
      'سيقوم نظام التشغيل لديك بإرشادك خلال الخطوات المتبقية.';

  @override
  String get defaultViewerSetSuccess =>
      'أصبح Picasa++ الآن عارض الصور الافتراضي للتنسيقات المدعومة.';

  @override
  String get defaultViewerFlowOpened =>
      'تم فتح إعدادات التطبيقات الافتراضية في النظام.';

  @override
  String get defaultViewerSetFailed =>
      'تعذر تعيين Picasa++ كعارض افتراضي تلقائيًا.';

  @override
  String get defaultViewerUnsupported =>
      'إعداد العارض الافتراضي غير متاح على هذه المنصة.';

  @override
  String get zoomOutTooltip => 'تصغير';

  @override
  String get zoomInTooltip => 'تكبير';

  @override
  String get actualSizeTooltip => 'الحجم الفعلي (1:1)';

  @override
  String get rotateLeftTooltip => 'تدوير لليسار';

  @override
  String get rotateRightTooltip => 'تدوير لليمين';

  @override
  String get showImageInfoTooltip => 'إظهار معلومات الصورة';

  @override
  String get hideImageInfoTooltip => 'إخفاء معلومات الصورة';

  @override
  String get previousImageTooltip => 'الصورة السابقة';

  @override
  String get nextImageTooltip => 'الصورة التالية';

  @override
  String get playSlideshowTooltip => 'تشغيل عرض الشرائح';

  @override
  String get pauseSlideshowTooltip => 'إيقاف عرض الشرائح مؤقتًا';

  @override
  String get imageLoadFailed => 'تعذّر تحميل الصورة';

  @override
  String get unknownValue => 'غير معروف';

  @override
  String get loadingValue => 'جارٍ التحميل…';

  @override
  String get infoImageLabel => 'الصورة';

  @override
  String infoImagePosition(int current, int total) {
    return '$current من $total';
  }

  @override
  String get infoTypeLabel => 'النوع';

  @override
  String get infoResolutionLabel => 'الدقة';

  @override
  String get infoFileSizeLabel => 'حجم الملف';

  @override
  String get infoCapturedLabel => 'تاريخ الالتقاط';

  @override
  String get infoModifiedLabel => 'تاريخ التعديل';

  @override
  String get infoCameraLabel => 'الكاميرا';

  @override
  String get infoLensLabel => 'العدسة';

  @override
  String get infoFocalLengthLabel => 'البعد البؤري';

  @override
  String get infoApertureLabel => 'فتحة العدسة';

  @override
  String get infoExposureLabel => 'التعريض';

  @override
  String get infoIsoLabel => 'ISO';

  @override
  String get sortTooltip => 'ترتيب الصور';

  @override
  String get sortByName => 'الاسم';

  @override
  String get sortByModified => 'تاريخ التعديل';

  @override
  String get sortBySize => 'حجم الملف';

  @override
  String get sortByType => 'نوع الملف';

  @override
  String get sortAscending => 'تصاعدي';

  @override
  String get sortDescending => 'تنازلي';

  @override
  String get keyboardShortcutsTitle => 'اختصارات لوحة المفاتيح';

  @override
  String get shortcutNextPrevious => 'الصورة التالية / السابقة';

  @override
  String get shortcutFirstLast => 'الصورة الأولى / الأخيرة';

  @override
  String get shortcutPlayPause => 'تشغيل / إيقاف عرض الشرائح';

  @override
  String get shortcutZoom => 'تكبير / تصغير';

  @override
  String get shortcutActualSize => 'الحجم الفعلي (1:1)';

  @override
  String get shortcutFit => 'ملاءمة النافذة';

  @override
  String get shortcutRotate => 'تدوير لليمين / لليسار';

  @override
  String get shortcutInfo => 'إظهار / إخفاء معلومات الصورة';

  @override
  String get shortcutHelp => 'إظهار اختصارات لوحة المفاتيح';

  @override
  String get shortcutClose => 'إغلاق Picasa++';

  @override
  String get closeLabel => 'إغلاق';

  @override
  String get moreActionsTooltip => 'إجراءات أخرى';

  @override
  String get renameAction => 'إعادة تسمية…';

  @override
  String get renameDialogTitle => 'إعادة تسمية الصورة';

  @override
  String get renameFieldLabel => 'اسم الملف';

  @override
  String get renameConfirm => 'إعادة تسمية';

  @override
  String get cancelLabel => 'إلغاء';

  @override
  String get renameErrorExists => 'يوجد ملف بهذا الاسم بالفعل.';

  @override
  String get renameErrorInvalid =>
      'لا يمكن استخدام هذا الاسم. تجنّب / \\ : * ? \" < > | والنقطة في البداية.';

  @override
  String get renameErrorFailed => 'تعذّرت إعادة تسمية الصورة.';

  @override
  String copyToFolderAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نسخ $count صور إلى مجلد…',
      one: 'نسخ إلى مجلد…',
    );
    return '$_temp0';
  }

  @override
  String moveToFolderAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نقل $count صور إلى مجلد…',
      one: 'نقل إلى مجلد…',
    );
    return '$_temp0';
  }

  @override
  String get copyHerePrompt => 'نسخ هنا';

  @override
  String get moveHerePrompt => 'نقل هنا';

  @override
  String get chooseDestinationMessage => 'اختر مجلدًا للصور.';

  @override
  String get copyImageAction => 'نسخ الصورة';

  @override
  String get revealInFinderAction => 'إظهار في Finder';

  @override
  String get revealInExplorerAction => 'إظهار في مستكشف الملفات';

  @override
  String get revealInFileManagerAction => 'إظهار في المجلد';

  @override
  String get openWithAction => 'فتح باستخدام…';

  @override
  String get openWithPrompt => 'فتح';

  @override
  String get trashName => 'سلة المهملات';

  @override
  String get recycleBinName => 'سلة المحذوفات';

  @override
  String moveToTrashAction(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نقل $count صور إلى $bin',
      one: 'نقل إلى $bin',
    );
    return '$_temp0';
  }

  @override
  String trashConfirmTitle(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'نقل $count صور إلى $bin؟',
      one: 'نقل هذه الصورة إلى $bin؟',
    );
    return '$_temp0';
  }

  @override
  String trashConfirmMessage(String bin) {
    return 'يمكنك استعادة الصور من $bin.';
  }

  @override
  String movedToTrashNotice(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم نقل $count صور إلى $bin',
      one: 'تم نقل صورة واحدة إلى $bin',
    );
    return '$_temp0';
  }

  @override
  String trashFailedNotice(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر نقل $count صور إلى $bin',
      one: 'تعذّر نقل صورة واحدة إلى $bin',
    );
    return '$_temp0';
  }

  @override
  String copiedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم نسخ $count صور',
      one: 'تم نسخ صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String movedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم نقل $count صور',
      one: 'تم نقل صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String copyFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر نسخ $count صور',
      one: 'تعذّر نسخ صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String moveFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر نقل $count صور',
      one: 'تعذّر نقل صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get imageCopiedNotice => 'تم نسخ الصورة إلى الحافظة';

  @override
  String get clipboardFailedNotice => 'تعذّر نسخ الصورة إلى الحافظة';

  @override
  String get revealFailedNotice => 'تعذّر إظهار الصورة في مجلدها';

  @override
  String get openWithFailedNotice => 'تعذّر فتح الصورة في هذا التطبيق';

  @override
  String selectionCount(int count) {
    return '$count محددة';
  }

  @override
  String get clearSelectionTooltip => 'مسح التحديد';

  @override
  String get shortcutRename => 'إعادة تسمية الصورة';

  @override
  String shortcutTrash(String bin) {
    return 'نقل إلى $bin';
  }

  @override
  String get shortcutCopyImage => 'نسخ الصورة أو النص المحدد';

  @override
  String get shortcutSelectAll => 'تحديد كل الصور';

  @override
  String get shortcutSelect => 'إضافة إلى التحديد / توسيعه';

  @override
  String get shortcutEscape => 'مسح التحديد أو الخروج من ملء الشاشة أو الإغلاق';

  @override
  String get clickLabel => 'نقرة';

  @override
  String get slideshowSectionTitle => 'عرض الشرائح';

  @override
  String get slideshowIntervalTitle => 'مدة كل صورة';

  @override
  String slideshowIntervalValue(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds ثوانٍ',
      one: 'ثانية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get slideshowShuffleTitle => 'ترتيب عشوائي';

  @override
  String get slideshowShuffleDescription => 'اعرض الصور بترتيب عشوائي.';

  @override
  String get slideshowLoopTitle => 'تكرار';

  @override
  String get slideshowLoopDescription => 'ابدأ من جديد بعد آخر صورة.';

  @override
  String get slideshowFullScreenTitle => 'ملء الشاشة أثناء عرض الشرائح';

  @override
  String get slideshowFullScreenDescription =>
      'التبديل إلى ملء الشاشة عند بدء عرض الشرائح.';

  @override
  String get enterFullScreenTooltip => 'ملء الشاشة';

  @override
  String get exitFullScreenTooltip => 'الخروج من ملء الشاشة';

  @override
  String get fillWindowTooltip => 'ملء النافذة';

  @override
  String get fitWindowTooltip => 'ملاءمة النافذة';

  @override
  String get shortcutFullScreen => 'تشغيل / إيقاف ملء الشاشة';

  @override
  String get shortcutFitFill => 'ملاءمة / ملء النافذة';

  @override
  String get dropToOpen => 'أفلت للفتح';

  @override
  String get rotationSavedNotice => 'تم حفظ التدوير';

  @override
  String get undoAction => 'تراجع';

  @override
  String rotationUnsupportedNotice(String format) {
    return 'لا يمكن حفظ التدوير لصور $format بعد';
  }

  @override
  String get rotationSaveFailedNotice =>
      'تعذّر حفظ التدوير. لم يتغيّر الملف الأصلي.';

  @override
  String get editImageTooltip => 'تحرير الصورة';

  @override
  String get editUnavailableTooltip => 'لا يمكن تحرير هذا النوع من الملفات';

  @override
  String get shortcutEdit => 'تحرير الصورة';

  @override
  String get editorTabFixes => 'إصلاحات أساسية';

  @override
  String get editorTabTuning => 'ضبط';

  @override
  String get editorTabEffects => 'تأثيرات';

  @override
  String get editorCrop => 'اقتصاص';

  @override
  String get editorStraighten => 'تقويم';

  @override
  String get editorRedEye => 'العين الحمراء';

  @override
  String get editorFeelingLucky => 'أشعر بالحظ';

  @override
  String get editorAutoContrast => 'تباين تلقائي';

  @override
  String get editorAutoColor => 'لون تلقائي';

  @override
  String get editorTuneFillLight => 'إضاءة التعبئة';

  @override
  String get editorTuneHighlights => 'الإضاءات';

  @override
  String get editorTuneShadows => 'الظلال';

  @override
  String get editorTuneTemperature => 'حرارة اللون';

  @override
  String get editorApply => 'تطبيق';

  @override
  String get editorReset => 'إعادة تعيين';

  @override
  String get editorClear => 'مسح';

  @override
  String get editorStrength => 'الشدة';

  @override
  String get effectBlackAndWhite => 'أبيض وأسود';

  @override
  String get effectSepia => 'بني داكن';

  @override
  String get effectWarmify => 'دفء';

  @override
  String get effectSaturation => 'التشبع';

  @override
  String get effectSharpen => 'زيادة الحدة';

  @override
  String get effectSoftFocus => 'تركيز ناعم';

  @override
  String get effectGlow => 'توهج';

  @override
  String get effectFilmGrain => 'حبيبات الفيلم';

  @override
  String get effectVignette => 'تظليل الحواف';

  @override
  String get editorCropHint =>
      'اسحب الإطار أو زواياه لاختيار ما تريد الاحتفاظ به.';

  @override
  String get editorCropSwapOrientation => 'عمودي / أفقي';

  @override
  String get editorCropFree => 'حر';

  @override
  String get editorCropOriginal => 'الأصلي';

  @override
  String get editorCropSquare => 'مربع';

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
      'حرّك شريط التمرير حتى يتوافق الأفق مع الشبكة.';

  @override
  String editorDegrees(String degrees) {
    return '$degrees°';
  }

  @override
  String get editorRedEyeHint =>
      'انقر على وسط كل عين حمراء. غيّر الحجم أولاً إذا كانت الدائرة صغيرة أو كبيرة جدًا.';

  @override
  String get editorRedEyeSize => 'الحجم';

  @override
  String get editorUndo => 'تراجع';

  @override
  String get editorRedo => 'إعادة';

  @override
  String get editorRevert => 'استعادة الأصل';

  @override
  String get editorExport => 'تصدير…';

  @override
  String get editorDone => 'تم';

  @override
  String get editorLoadFailed => 'تعذّر فتح هذه الصورة للتحرير.';

  @override
  String get editorSaveFailed =>
      'تعذّر حفظ التعديلات في هذا المجلد. ستُفقد عند إغلاق Picasa++.';

  @override
  String editorExported(String name) {
    return 'تم حفظ نسخة باسم $name';
  }

  @override
  String get editorExportFailed => 'تعذّر تصدير الصورة';

  @override
  String exportDialogTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصدير $count صور',
      one: 'تصدير الصورة',
    );
    return '$_temp0';
  }

  @override
  String get exportDialogDescription =>
      'تُحفظ النسخ المعدّلة كملفات جديدة. لا تتغير الملفات الأصلية أبدًا.';

  @override
  String get exportFormatLabel => 'التنسيق';

  @override
  String get exportFormatJpeg => 'JPEG';

  @override
  String get exportFormatPng => 'PNG';

  @override
  String get exportSizeLabel => 'الحجم';

  @override
  String get exportSizeOriginal => 'الحجم الكامل';

  @override
  String exportSizePixels(int size) {
    return '$size بكسل للضلع الأطول';
  }

  @override
  String exportQualityLabel(int quality) {
    return 'الجودة: $quality';
  }

  @override
  String get exportChooseFolder => 'اختيار مجلد…';

  @override
  String exportAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصدير $count صور…',
      one: 'تصدير…',
    );
    return '$_temp0';
  }

  @override
  String exportedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تصدير $count صور',
      one: 'تم تصدير صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String exportFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر تصدير $count صور',
      one: 'تعذّر تصدير صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String quickFixMenu(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إصلاح سريع لـ $count صور',
      one: 'إصلاح سريع',
    );
    return '$_temp0';
  }

  @override
  String get removeEditsAction => 'إزالة التعديلات';

  @override
  String quickFixAppliedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحرير $count صور',
      one: 'تم تحرير صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String quickFixFailedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تعذّر تحرير $count صور',
      one: 'تعذّر تحرير صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String editsRemovedNotice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إزالة التعديلات من $count صور',
      one: 'تمت إزالة التعديلات من صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get editedBadgeTooltip => 'معدّلة';

  @override
  String get starTooltip => 'تمييز بنجمة (S)';

  @override
  String get unstarTooltip => 'إزالة النجمة (S)';

  @override
  String get starredBadgeTooltip => 'مميّزة بنجمة';

  @override
  String get shortcutStar => 'تمييز / إزالة النجمة';

  @override
  String get captionTagsAction => 'التعليق والوسوم…';

  @override
  String get captionTagsTitle => 'التعليق والوسوم';

  @override
  String get captionLabel => 'التعليق';

  @override
  String get tagsLabel => 'الوسوم';

  @override
  String get tagsHint => 'افصل بين الوسوم بفواصل';

  @override
  String get saveLabel => 'حفظ';

  @override
  String hideFromLibraryAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إخفاء $count صور من المكتبة',
      one: 'إخفاء من المكتبة',
    );
    return '$_temp0';
  }

  @override
  String showInLibraryAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إظهار $count صور في المكتبة',
      one: 'إظهار في المكتبة',
    );
    return '$_temp0';
  }

  @override
  String get photoInfoSaveFailedNotice =>
      'تعذّر حفظ النجمة أو التعليق أو الوسوم في هذا المجلد';

  @override
  String get libraryTitle => 'المكتبة';

  @override
  String get shortcutLibrary => 'فتح المكتبة';

  @override
  String get libraryAllPhotos => 'كل الصور';

  @override
  String get libraryStarred => 'المميّزة بنجمة';

  @override
  String get libraryAlbums => 'الألبومات';

  @override
  String get libraryFolders => 'المجلدات';

  @override
  String get libraryNoAlbums => 'لا توجد ألبومات بعد';

  @override
  String get libraryNewAlbum => 'ألبوم جديد';

  @override
  String get libraryAlbumName => 'اسم الألبوم';

  @override
  String get libraryCreate => 'إنشاء';

  @override
  String get libraryRenameAlbum => 'إعادة تسمية الألبوم';

  @override
  String get libraryDeleteAlbum => 'حذف الألبوم';

  @override
  String libraryDeleteAlbumTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get libraryDeleteAlbumMessage =>
      'تبقى الصور في مكانها؛ يُحذف الألبوم فقط.';

  @override
  String libraryAlbumCreated(String name) {
    return 'تم إنشاء الألبوم «$name»';
  }

  @override
  String get libraryAddToAlbum => 'إضافة إلى ألبوم';

  @override
  String get libraryRemoveFromAlbum => 'إزالة من الألبوم';

  @override
  String libraryAddedToAlbum(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إضافة $count صور إلى الألبوم',
      one: 'تمت إضافة صورة واحدة إلى الألبوم',
    );
    return '$_temp0';
  }

  @override
  String libraryRemovedFromAlbum(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تمت إزالة $count صور من الألبوم',
      one: 'تمت إزالة صورة واحدة من الألبوم',
    );
    return '$_temp0';
  }

  @override
  String get libraryAddFolder => 'إضافة مجلد…';

  @override
  String get libraryRemoveFolder => 'إزالة من المكتبة';

  @override
  String get libraryRemoveFolderTitle => 'إزالة هذا المجلد من المكتبة؟';

  @override
  String libraryRemoveFolderMessage(String path) {
    return 'سيتوقف Picasa++ عن عرض الصور من $path. لن يتغير أي شيء على القرص.';
  }

  @override
  String get libraryHideFolder => 'إخفاء المجلد';

  @override
  String get libraryShowFolder => 'إظهار المجلد';

  @override
  String get libraryRevealFolder => 'إظهار في مدير الملفات';

  @override
  String get libraryShowHidden => 'إظهار الصور المخفية';

  @override
  String get libraryHideHidden => 'عدم إظهار الصور المخفية';

  @override
  String get libraryRescan => 'إعادة فحص المجلدات';

  @override
  String get libraryThumbnailSize => 'حجم الصور المصغّرة';

  @override
  String get librarySearchHint =>
      'ابحث في الأسماء والتعليقات والوسوم والتواريخ…';

  @override
  String get libraryClearSearch => 'مسح البحث';

  @override
  String get libraryEmptyTitle => 'أنشئ مكتبة صورك';

  @override
  String get libraryEmptyMessage =>
      'أضف المجلدات التي تحفظ فيها صورك. يعثر Picasa++ على كل الصور فيها ويرتبها حسب الشهر ويُبقي القائمة محدّثة. تبقى ملفاتك في مكانها.';

  @override
  String libraryScanning(int count) {
    return 'جارٍ البحث عن الصور… تم العثور على $count';
  }

  @override
  String get libraryNoMatches => 'لا توجد صور تطابق بحثك';

  @override
  String get libraryNothingHere => 'لا توجد صور هنا';

  @override
  String libraryPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور',
      one: 'صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get libraryStar => 'تمييز بنجمة';

  @override
  String get libraryUnstar => 'إزالة النجمة';

  @override
  String get duplicatesTitle => 'البحث عن التكرارات';

  @override
  String get duplicatesSearching => 'جارٍ مقارنة الصور…';

  @override
  String get duplicatesNone => 'لم يتم العثور على صور مكررة';

  @override
  String duplicatesSummary(int count, String bin) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count مجموعات من الصور المتطابقة. احتفظ بنسخة واحدة من كل مجموعة وانقل الباقي إلى $bin.',
      one:
          'مجموعة واحدة من الصور المتطابقة. احتفظ بنسخة واحدة وانقل الباقي إلى $bin.',
    );
    return '$_temp0';
  }

  @override
  String get duplicatesKeepOnly => 'الاحتفاظ بهذه فقط';

  @override
  String get libraryPickFolderMessage =>
      'اختر مجلدًا يحتوي على صور. ستُضمَّن مجلداته الفرعية.';

  @override
  String get libraryOpenFailed => 'تعذّر فتح المكتبة';

  @override
  String shareAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مشاركة $count صور…',
      one: 'مشاركة…',
    );
    return '$_temp0';
  }

  @override
  String get shareFailedNotice => 'تعذّر فتح قائمة المشاركة';

  @override
  String get importTitle => 'استيراد الصور';

  @override
  String get importDevices => 'الكاميرات والبطاقات';

  @override
  String get importRefreshDevices => 'البحث عن الكاميرات والبطاقات';

  @override
  String get importNoDevices =>
      'لا يوجد جهاز متصل. وصّل كاميرا أو أدخل بطاقة ذاكرة.';

  @override
  String get importFromFolder => 'من مجلد…';

  @override
  String get importChooseSource =>
      'اختر كاميرا أو بطاقة أو مجلدًا على اليسار. تُنسخ الصور إلى مجلدات مؤرخة؛ ولا يتغير شيء على البطاقة.';

  @override
  String importDestination(String folder) {
    return 'إلى $folder / السنة / التاريخ';
  }

  @override
  String get importChangeDestination => 'تغيير…';

  @override
  String get importNothingFound => 'لم يتم العثور على صور هنا';

  @override
  String get importAlreadyImported => 'مستوردة';

  @override
  String importSelectedCount(int selected, int total) {
    return 'تم تحديد $selected من $total';
  }

  @override
  String get importSelectNew => 'تحديد الجديدة';

  @override
  String get importSelectNone => 'إلغاء التحديد';

  @override
  String importButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'استيراد $count صور',
      one: 'استيراد صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total) {
    return 'جارٍ نسخ $done من $total…';
  }

  @override
  String importDone(int copied, int skipped, int failed) {
    return 'تم استيراد $copied، وتخطي $skipped موجودة، وفشل $failed';
  }

  @override
  String get collageAction => 'إنشاء صورة مجمّعة…';

  @override
  String get collageButton => 'صورة مجمّعة…';

  @override
  String collageTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صورة مجمّعة من $count صور',
      one: 'صورة مجمّعة من صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get collageMosaic => 'فسيفساء';

  @override
  String get collageGrid => 'شبكة';

  @override
  String get collageContactSheet => 'ورقة معاينة';

  @override
  String get collageHint =>
      'تُبقي الفسيفساء كل صورة كاملة؛ وتقصّ الشبكة الصور إلى خلايا متساوية.';

  @override
  String get collageContactSheetHint =>
      'صفحات A4 تحوي 35 صورة مصغّرة مع أسماء ملفاتها، جاهزة للطباعة.';

  @override
  String get collageSpacing => 'التباعد';

  @override
  String get collageBackground => 'الخلفية';

  @override
  String get collageWhite => 'أبيض';

  @override
  String get collageBlack => 'أسود';

  @override
  String get collageCharcoal => 'فحمي';

  @override
  String collageSizeWide(int width, int height) {
    return 'شاشة عريضة ($width × $height)';
  }

  @override
  String collageSizeLarge(int width, int height) {
    return 'كبير 3:2 ($width × $height)';
  }

  @override
  String collageSizeSquare(int width, int height) {
    return 'مربع ($width × $height)';
  }

  @override
  String collageSizePortrait(int width, int height) {
    return 'عمودي 2:3 ($width × $height)';
  }

  @override
  String get collageWorking => 'جارٍ إنشاء الصورة المجمّعة…';

  @override
  String collageSaved(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم حفظ $count صفحات، أولها $name',
      one: 'تم حفظ $name',
    );
    return '$_temp0';
  }

  @override
  String get collageFailed => 'تعذّر إنشاء الصورة المجمّعة';

  @override
  String get collageFileName => 'صورة مجمعة';

  @override
  String get contactSheetFileName => 'ورقة معاينة';

  @override
  String get placesTitle => 'الأماكن';

  @override
  String get placesEmpty =>
      'لا توجد صور بموقع بعد. صور الهاتف عادةً تحمل موقعًا؛ أما غيرها فحدّدها واختر تعيين الموقع.';

  @override
  String get placesSetLocation => 'تعيين الموقع…';

  @override
  String get placesPickHint =>
      'انقر على الخريطة حيث التُقطت الصور. مرّر للتكبير واسحب للتحريك. لا تتغير ملفات الصور.';

  @override
  String get placesNoPointYet => 'لم يتم اختيار مكان بعد';

  @override
  String get placesRemoveLocation => 'إزالة الموقع';

  @override
  String printAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'طباعة $count صور…',
      one: 'طباعة…',
    );
    return '$_temp0';
  }

  @override
  String printTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'طباعة $count صور',
      one: 'طباعة صورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get printPerPage => 'الصور في كل صفحة';

  @override
  String get printHint =>
      'تُوضع الصور في مساحتها دون قصّ ومع تطبيق تعديلاتك. يُختار حجم الورق واتجاهه في النافذة التالية.';

  @override
  String get printContinue => 'متابعة…';

  @override
  String get printPreparing => 'جارٍ تجهيز الصور للطباعة…';

  @override
  String printJobName(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'صور Picasa++ ($count)',
      one: 'صورة Picasa++',
    );
    return '$_temp0';
  }

  @override
  String get printFailed => 'تعذّرت طباعة هذه الصور';

  @override
  String get liveTextCopy => 'نسخ النص';

  @override
  String get liveTextSelectAll => 'تحديد كل النص';

  @override
  String get liveTextCopiedNotice => 'تم نسخ النص إلى الحافظة';

  @override
  String get liveTextSettingTitle => 'تحديد النص في الصور';

  @override
  String get liveTextSettingDescription =>
      'مرّر المؤشر فوق النص في الصورة لتحديده ونسخه. يتم التعرف على النص على جهاز Mac هذا ولا يُرفع أي شيء.';

  @override
  String get peopleTitle => 'الأشخاص';

  @override
  String get peopleUnavailable => 'يتطلب البحث عن الوجوه نظام macOS حاليًا.';

  @override
  String peopleScanning(int done, int total) {
    return 'جارٍ البحث عن الوجوه… $done من $total صورة';
  }

  @override
  String peopleSummary(int people, int faces) {
    String _temp0 = intl.Intl.pluralLogic(
      people,
      locale: localeName,
      other: '$people أشخاص',
      one: 'شخص واحد',
      zero: 'لم يُسمَّ أحد بعد',
    );
    String _temp1 = intl.Intl.pluralLogic(
      faces,
      locale: localeName,
      other: '$faces وجوه بلا اسم',
      one: 'وجه واحد بلا اسم',
      zero: 'لا وجوه بلا اسم',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get peoplePrivacy =>
      'يتم العثور على الوجوه على جهاز Mac هذا؛ ولا يُرفع أي شيء.';

  @override
  String get peopleLookingForFaces => 'جارٍ البحث عن الوجوه في صورك…';

  @override
  String get peopleNoFaces => 'لم يتم العثور على وجوه في المكتبة';

  @override
  String get peopleNamed => 'الأشخاص';

  @override
  String get peopleUnnamed => 'وجوه بلا اسم';

  @override
  String get peopleUnnamedHint =>
      'تُجمَع الوجوه المتشابهة. سمِّ مجموعة، أو انقر على وجوه لاختيارها فقط أولًا. المجموعات تخمين — تحقّق قبل التسمية.';

  @override
  String peopleShowMore(int count) {
    return 'عرض المزيد ($count مجموعات أخرى)';
  }

  @override
  String get peopleFace => 'وجه';

  @override
  String peopleFaceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count وجوه',
      one: 'وجه واحد',
    );
    return '$_temp0';
  }

  @override
  String peopleFacesPicked(int picked, int count) {
    return 'تم اختيار $picked من $count';
  }

  @override
  String get peopleName => 'تسمية…';

  @override
  String get peopleIgnore => 'تجاهل';

  @override
  String peopleWhoIsThis(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لمن هذه الوجوه الـ$count؟',
      one: 'من هذا؟',
    );
    return '$_temp0';
  }

  @override
  String get peopleNameLabel => 'الاسم';

  @override
  String get peopleBack => 'كل الأشخاص';

  @override
  String get peopleRename => 'إعادة التسمية';

  @override
  String get peopleForget => 'نسيان الاسم';

  @override
  String peopleForgetTitle(String name) {
    return 'نسيان «$name»؟';
  }

  @override
  String get peopleForgetMessage =>
      'تعود وجوههم إلى الوجوه بلا اسم. لا تتغير الصور.';

  @override
  String peopleIsThis(String name) {
    return 'هل هذا $name؟';
  }

  @override
  String get peopleYes => 'نعم';

  @override
  String get peopleNo => 'لا';

  @override
  String get menuFile => 'ملف';

  @override
  String get menuEdit => 'تحرير';

  @override
  String get menuView => 'عرض';

  @override
  String get menuImage => 'صورة';

  @override
  String get menuGo => 'انتقال';

  @override
  String get menuWindow => 'نافذة';

  @override
  String get menuHelp => 'مساعدة';

  @override
  String get menuSettings => 'الإعدادات…';

  @override
  String get menuOpen => 'فتح…';

  @override
  String get menuCopy => 'نسخ';

  @override
  String get menuSelectAll => 'تحديد الكل';

  @override
  String get menuCloseWindow => 'إغلاق النافذة';

  @override
  String get menuEditImage => 'تحرير…';

  @override
  String get menuFirstImage => 'الصورة الأولى';

  @override
  String get menuLastImage => 'الصورة الأخيرة';

  @override
  String get menuZoomToFit => 'ملاءمة النافذة';

  @override
  String get thumbnailCacheTitle => 'ذاكرة الصور المصغّرة';

  @override
  String thumbnailCacheDescription(String size) {
    return '$size على القرص. تُبقي التمرير في المكتبة سريعًا.';
  }

  @override
  String get thumbnailCacheEmpty => 'لا توجد صور مصغّرة محفوظة';

  @override
  String get thumbnailCacheCalculating => 'جارٍ حساب الحجم…';

  @override
  String get thumbnailCacheClear => 'مسح…';

  @override
  String get thumbnailCacheClearTitle => 'هل تريد مسح ذاكرة الصور المصغّرة؟';

  @override
  String thumbnailCacheClearMessage(String size) {
    return 'سيؤدي هذا إلى تحرير $size. سيُعاد إنشاء الصور المصغّرة أثناء التصفح، لذا قد تكون المكتبة أبطأ في البداية. لن تتأثر صورك وتعديلاتك وألبوماتك.';
  }

  @override
  String get thumbnailCacheClearConfirm => 'مسح';

  @override
  String get thumbnailCacheCleared => 'تم مسح ذاكرة الصور المصغّرة';

  @override
  String get thumbnailCacheClearFailed => 'تعذّر مسح ذاكرة الصور المصغّرة';

  @override
  String get libraryExpandFolder => 'توسيع';

  @override
  String get libraryCollapseFolder => 'طي';

  @override
  String get libraryExpandAll => 'توسيع الكل';

  @override
  String get libraryCollapseAll => 'طي الكل';

  @override
  String get libraryLocateOpenFolder => 'إظهار المجلد المفتوح في القائمة';

  @override
  String get libraryResizeSidebar =>
      'اسحب لتغيير الحجم، وانقر مرتين لإعادة الضبط';

  @override
  String get libraryOpenPhoto => 'فتح في العارض';
}
