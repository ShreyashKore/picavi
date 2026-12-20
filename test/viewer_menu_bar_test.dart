import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oiv/l10n/generated/app_localizations.dart';
import 'package:oiv/viewer/presentation/widgets/viewer_actions_menu.dart';
import 'package:oiv/viewer/presentation/widgets/viewer_menu_bar.dart';

/// Records the menus a [PlatformMenuBar] hands to the platform.
class _RecordingDelegate extends PlatformMenuDelegate {
  List<PlatformMenuItem> menus = const [];

  @override
  void clearMenus() => menus = const [];

  @override
  bool debugLockDelegate(BuildContext context) => true;

  @override
  bool debugUnlockDelegate(BuildContext context) => true;

  @override
  void setMenus(List<PlatformMenuItem> topLevelMenus) => menus = topLevelMenus;
}

Iterable<PlatformMenuItem> _flatten(Iterable<PlatformMenuItem> items) sync* {
  for (final item in items) {
    yield item;
    if (item is PlatformMenu) {
      yield* _flatten(item.menus);
    } else if (item is PlatformMenuItemGroup) {
      yield* _flatten(item.members);
    }
  }
}

void main() {
  late _RecordingDelegate delegate;

  setUp(() {
    delegate = _RecordingDelegate();
    WidgetsBinding.instance.platformMenuDelegate = delegate;
  });

  Future<void> pumpMenu(WidgetTester tester, ViewerMenuActions actions) {
    return tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ViewerMenuBar(actions: actions, child: const SizedBox()),
      ),
    );
  }

  PlatformMenuItem? find(String label) {
    for (final item in _flatten(delegate.menus)) {
      if (item is! PlatformProvidedMenuItem && item.label == label) {
        return item;
      }
    }
    return null;
  }

  testWidgets('builds the expected top-level menus', (tester) async {
    await pumpMenu(tester, const ViewerMenuActions());

    expect(delegate.menus.map((menu) => menu.label), [
      'Picasa++',
      'File',
      'Edit',
      'View',
      'Image',
      'Go',
      'Window',
      'Help',
    ]);
  });

  testWidgets('disables image items when there is no image', (tester) async {
    await pumpMenu(
      tester,
      ViewerMenuActions(onOpen: () {}, onSettings: () {}, onLibrary: () {}),
    );

    expect(find('Open…')!.onSelected, isNotNull);
    expect(find('Settings…')!.onSelected, isNotNull);
    expect(find('Library')!.onSelected, isNotNull);
    for (final label in [
      'Rename…',
      'Copy',
      'Select All',
      'Rotate right',
      'Edit…',
      'Sepia',
      'Next image',
    ]) {
      expect(find(label)!.onSelected, isNull, reason: label);
    }
  });

  testWidgets('enables image items and routes file actions', (tester) async {
    final actions = <ViewerFileAction>[];
    var rotated = false;
    await pumpMenu(
      tester,
      ViewerMenuActions(
        onFileAction: actions.add,
        onRotateRight: () => rotated = true,
        onCopy: () {},
        canEdit: true,
      ),
    );

    find('Rename…')!.onSelected!();
    find('Edit…')!.onSelected!();
    find('Rotate right')!.onSelected!();

    expect(actions, [ViewerFileAction.rename, ViewerFileAction.edit]);
    expect(rotated, isTrue);
    expect(find('Copy')!.onSelected, isNotNull);
    // Remove edits needs edits; Edit… needs an editable file type.
    expect(find('Remove edits')!.onSelected, isNull);
  });

  testWidgets('uses ⌘ shortcuts', (tester) async {
    await pumpMenu(tester, const ViewerMenuActions());

    final copy = find('Copy')!.shortcut! as SingleActivator;
    expect(copy.trigger, LogicalKeyboardKey.keyC);
    expect(copy.meta, isTrue);
    final library = find('Library')!.shortcut! as SingleActivator;
    expect(library.shift, isTrue);
  });
}
