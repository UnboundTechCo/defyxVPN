import 'package:defyx_vpn/features/connection_methods/domain/method_sections.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/method_sections_fixtures.dart';
import 'helpers/method_sections_pump.dart';

// The method-section tests' shared helpers, by the names the tests use.
const _item = methodItem;

void main() {
  group('Connection method sections (widget)', () {
    tearDown(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
    });

    const pump = pumpMethodSections;

    testWidgets('each premium location keeps its usage icon; SOS and market '
        'locations have none', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      await pump(
        tester,
        above: above,
        methods: MethodLayout.normalize(
          MethodLayout.groupPlansByName([
            _item('Gold DE', isPremium: true),
            _item('Gold NL', isPremium: true),
            _item('Gold SOS', isPremium: true),
            _item('Fast TR', isMarket: true),
            _item('Fast SOS', isMarket: true),
          ]),
        ),
        expanded: const {
          'section:market': true,
          'plan:name:premium:Gold': true,
          'plan:name:market:Fast': true,
        },
      );

      Finder usageIcon(String rowTitle, {int row = 0}) => find.descendant(
        of: find
            .ancestor(
              of: find.text(rowTitle),
              matching: find.byType(SettingsItemWidget),
            )
            .at(row),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SvgPicture &&
              widget.bytesLoader is SvgAssetLoader &&
              (widget.bytesLoader as SvgAssetLoader).assetName ==
                  'assets/icons/info.svg',
        ),
      );

      expect(usageIcon('GERMANY'), findsOneWidget);
      expect(usageIcon('NETHERLANDS'), findsOneWidget);
      expect(find.text('SOS'), findsNWidgets(2));
      expect(usageIcon('SOS', row: 0), findsNothing);
      expect(usageIcon('TURKEY'), findsNothing);
      expect(usageIcon('SOS', row: 1), findsNothing);
    });

    testWidgets('TV: OK opens and closes; Right reaches the plan switch', (
      tester,
    ) async {
      TvSupport.debugIsTv = true;
      addTearDown(() => TvSupport.debugIsTv = false);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final above = FocusNode();
      addTearDown(above.dispose);
      final calls = await pump(tester, above: above);

      FocusNode rowFocus(String text) =>
          Focus.of(tester.element(find.text(text)));
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      above.requestFocus();
      await tester.pumpAndSettle();
      await press(LogicalKeyboardKey.arrowDown);
      expect(rowFocus('PREMIUM').hasPrimaryFocus, isTrue);
      await press(LogicalKeyboardKey.arrowDown);
      expect(rowFocus('GOLD').hasPrimaryFocus, isTrue);

      // Right moves to the plan's switch; OK there turns the plan off.
      await press(LogicalKeyboardKey.arrowRight);
      expect(rowFocus('GOLD').hasPrimaryFocus, isFalse);
      await press(LogicalKeyboardKey.select);
      expect(calls.plans, ['g']);
      expect(calls.expansions, isEmpty);

      // Back on the row, OK closes the plan.
      await press(LogicalKeyboardKey.arrowLeft);
      expect(rowFocus('GOLD').hasPrimaryFocus, isTrue);
      await press(LogicalKeyboardKey.select);
      expect(find.text('GERMANY'), findsNothing);
      expect(calls.expansions, [('plan:g', false)]);
    });
  });
}
