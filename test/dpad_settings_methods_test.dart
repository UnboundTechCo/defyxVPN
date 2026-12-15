// D-pad (TV remote) navigation tests for the Android TV "Missing DPad
// functionality" fixes.

import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_sections.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group_widget.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/dpad_test_app.dart';

const _box = dpadTestBox;

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  group('Settings connection methods', () {
    SettingsItem item(String name, int order) => SettingsItem(
      id: name,
      title: name,
      isEnabled: true,
      isAccessible: true,
      sortOrder: order,
      description: 'About $name',
    );

    /// Runs the connection-method list the way the Settings page shows it:
    /// inside the page's scroll view, with other controls above and below.
    Future<void> exerciseConnectionMethods(
      WidgetTester tester, {
      required bool tv,
    }) async {
      TvSupport.debugIsTv = tv;
      addTearDown(() => TvSupport.debugIsTv = false);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;

      final above = FocusNode(debugLabel: 'above');
      final below = FocusNode(debugLabel: 'below');
      addTearDown(above.dispose);
      addTearDown(below.dispose);
      final toggled = <String>[];
      final reorders = <(int, int)>[];
      var items = [item('alpha', 0), item('bravo', 1), item('charlie', 2)];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hapticsProvider.overrideWith((ref) => HapticsNotifier(prefs)),
          ],
          child: ScreenUtilInit(
            designSize: const Size(393, 852),
            builder: (context, child) => MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SingleChildScrollView(
                  child: Column(
                    children: [
                      TvFocusable(
                        focusNode: above,
                        onTap: () {},
                        child: _box(),
                      ),
                      StatefulBuilder(
                        builder: (context, setState) => SettingsGroupWidget(
                          group: SettingsGroup(
                            id: 'connection_method',
                            title: 'CONNECTION METHOD',
                            items: items,
                            isDraggable: true,
                          ),
                          onToggle: (groupId, itemId) => toggled.add(itemId),
                          onReorderBlocks: (blocks, from, to) {
                            reorders.add((from, to));
                            setState(
                              () => items = MethodLayout.reorderBlocks(
                                items,
                                blocks,
                                from,
                                to,
                              ),
                            );
                          },
                        ),
                      ),
                      TvFocusable(
                        focusNode: below,
                        onTap: () {},
                        child: _box(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      FocusNode rowFocus(String title) =>
          Focus.of(tester.element(find.text(title)));

      // The methods sit in their section, open because it's the first one.
      expect(find.text('BUILT-IN'), findsOneWidget);
      expect(find.text('3 of 3'), findsOneWidget);

      if (tv) {
        // Entering from above must land on the list, not skip past it: first
        // the section header, then its first method.
        above.requestFocus();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(rowFocus('BUILT-IN').hasPrimaryFocus, isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(rowFocus('ALPHA').hasPrimaryFocus, isTrue);
      } else {
        rowFocus('ALPHA').requestFocus();
        await tester.pumpAndSettle();
      }
      expect(find.text('About alpha'), findsOneWidget);
      expect(find.text('Hold OK to reorder'), findsOneWidget);

      // Short OK press toggles the method.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      expect(toggled, ['alpha']);

      // Holding OK starts the move mode.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(find.text('▲ ▼ to move · OK to finish'), findsOneWidget);

      // Down moves it below BRAVO; focus stays on the moved row.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(reorders, [(0, 1)]);
      expect(
        tester.getTopLeft(find.text('BRAVO')).dy,
        lessThan(tester.getTopLeft(find.text('ALPHA')).dy),
      );
      expect(rowFocus('ALPHA').hasPrimaryFocus, isTrue);

      // OK ends the move mode without toggling.
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await tester.pumpAndSettle();
      expect(find.text('Hold OK to reorder'), findsOneWidget);
      expect(toggled, ['alpha']);

      // Down navigates again instead of moving.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(reorders, [(0, 1)]);
      expect(rowFocus('CHARLIE').hasPrimaryFocus, isTrue);

      if (tv) {
        // ...and leaves the list at its end.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(below.hasPrimaryFocus, isTrue);
      }
    }

    testWidgets('TV: the list is reachable; OK toggles; hold OK, then Down '
        'moves the method and keeps focus on it', (tester) async {
      await exerciseConnectionMethods(tester, tv: true);
    });

    testWidgets('touch layout (ReorderableListView): the D-pad move mode '
        'keeps focus on the moved row', (tester) async {
      await exerciseConnectionMethods(tester, tv: false);
    });
  });
}
