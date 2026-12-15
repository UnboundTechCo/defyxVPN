import 'package:defyx_vpn/features/connection_methods/domain/method_sections.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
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

    testWidgets('empty sections are hidden; the first section and its only '
        'plan start open, the others closed', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      final calls = await pump(tester, above: above);

      expect(find.text('PREMIUM'), findsOneWidget);
      expect(find.text('MARKET'), findsOneWidget);
      expect(find.text('BUILT-IN'), findsOneWidget);
      expect(find.text('REWARDS'), findsNothing);
      expect(find.text('3 of 3'), findsOneWidget);
      expect(find.text('1 of 2'), findsOneWidget);

      // The plan shows its locations under its own name, with their flags.
      expect(find.text('GOLD'), findsOneWidget);
      expect(find.text('GERMANY'), findsOneWidget);
      expect(find.text('NETHERLANDS'), findsOneWidget);
      Finder flag(String code) => find.byWidgetPredicate(
        (widget) =>
            widget is SvgPicture &&
            widget.bytesLoader is SvgAssetLoader &&
            (widget.bytesLoader as SvgAssetLoader).assetName ==
                'assets/flags/$code.svg',
      );
      expect(flag('de'), findsOneWidget);
      expect(flag('nl'), findsOneWidget);
      expect(find.byIcon(Icons.support), findsOneWidget);
      expect(find.text('SOS'), findsOneWidget);

      // Market starts closed; opening it shows the seller and days left.
      expect(find.text('FAST'), findsNothing);
      await tester.tap(find.text('MARKET'));
      await tester.pumpAndSettle();
      expect(find.text('FAST'), findsOneWidget);
      // Parts are wrapped in Unicode isolates so mixed scripts keep order.
      expect(
        find.text(
          '\u2068by \u2068NovaNet\u2069\u2069 · \u20689 days left\u2069',
        ),
        findsOneWidget,
      );

      // Tapping the plan closes it; its switch turns the plan off.
      await tester.tap(find.text('GOLD'));
      await tester.pumpAndSettle();
      expect(find.text('GERMANY'), findsNothing);
      await tester.tap(find.byType(DefyxSwitch).first);
      await tester.pumpAndSettle();

      expect(calls.expansions, [('section:market', true), ('plan:g', false)]);
      expect(calls.plans, ['g']);
    });

    testWidgets('a plan\'s own config is listed as its subscription link, '
        'with its own switch', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      final calls = await pump(
        tester,
        above: above,
        methods: MethodLayout.normalize(
          MethodLayout.groupPlansByName([
            _item('Silver', isPremium: true),
            _item('Silver sos', isPremium: true),
            _item('Warp'),
          ]),
        ),
      );

      // Silver is the only plan in Premium, so it starts open. Its name isn't
      // repeated under it.
      expect(find.text('SILVER'), findsOneWidget);
      expect(find.text('SUBSCRIPTION'), findsOneWidget);
      expect(find.text('SOS'), findsOneWidget);
      expect(find.byIcon(Icons.link), findsOneWidget);

      // The plan's switch turns the plan off; the link's switch only the link.
      await tester.tap(find.byType(DefyxSwitch).at(0));
      await tester.pumpAndSettle();
      expect(calls.plans, ['name:premium:Silver']);
      await tester.tap(find.byType(DefyxSwitch).at(1));
      await tester.pumpAndSettle();
      expect(calls.toggled, ['Silver']);
    });

    testWidgets('while a plan is off, the rows under it show off and can\'t '
        'be switched', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      final calls = await pump(
        tester,
        above: above,
        methods: MethodLayout.normalize(
          MethodLayout.groupPlansByName([
            _item('Silver', isPremium: true),
            _item('Silver sos', isPremium: true),
            _item('Warp'),
          ]),
        ),
        disabledPlans: const ['name:premium:Silver'],
      );

      final switches = tester
          .widgetList<DefyxSwitch>(find.byType(DefyxSwitch))
          .toList();
      expect(switches[0].value, isFalse); // the plan
      // Its subscription link and SOS, both saved as on.
      for (final row in switches.sublist(1, 3)) {
        expect(row.value, isFalse);
        expect(row.enabled, isFalse);
      }

      await tester.tap(find.text('SUBSCRIPTION'));
      await tester.tap(find.text('SOS'));
      await tester.tap(find.byType(DefyxSwitch).at(2));
      await tester.pumpAndSettle();
      expect(calls.toggled, isEmpty);
    });

    testWidgets('a user with only the free methods sees them open, even if '
        'they once closed them', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      await pump(
        tester,
        above: above,
        methods: MethodLayout.normalize([_item('Warp'), _item('Psiphon')]),
        expanded: const {'section:builtIn': false},
      );
      expect(find.text('BUILT-IN'), findsOneWidget);
      expect(find.text('WARP'), findsOneWidget);
      expect(find.text('PSIPHON'), findsOneWidget);
    });
  });
}
