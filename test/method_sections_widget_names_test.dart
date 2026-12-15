import 'package:defyx_vpn/features/connection_methods/domain/method_sections.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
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

    testWidgets('with paid sections above, a closed Built-in stays closed', (
      tester,
    ) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      await pump(
        tester,
        above: above,
        methods: MethodLayout.normalize([
          _item('Gold', isPremium: true),
          _item('Warp'),
        ]),
        expanded: const {'section:builtIn': false},
      );
      expect(find.text('GOLD'), findsOneWidget);
      expect(find.text('WARP'), findsNothing);
    });

    testWidgets('long location and plan names end in "..." after 20 '
        'characters', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      await pump(
        tester,
        above: above,
        methods: MethodLayout.normalize(
          MethodLayout.groupPlansByName([
            _item(
              'Platinum Unlimited Pro Frankfurt Am Main Datacenter',
              isPremium: true,
            ),
            _item('Platinum Unlimited Pro SOS', isPremium: true),
          ]),
        ),
      );
      // Cut titles are wrapped in a Unicode isolate for right-to-left text.
      expect(find.text('\u2068PLATINUM UNLIMITED P...\u2069'), findsOneWidget);
      expect(find.text('\u2068FRANKFURT AM MAIN DA...\u2069'), findsOneWidget);
    });

    testWidgets('in Persian, rows run right to left: handle, flag and name '
        'on the right, switch on the left', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      await pump(
        tester,
        above: above,
        locale: const Locale('fa'),
        methods: MethodLayout.normalize(
          MethodLayout.groupPlansByName([
            _item('Gold DE', isPremium: true),
            _item('Gold SOS', isPremium: true),
          ]),
        ),
      );

      final name = tester.getCenter(find.text('آلمان'));
      final flag = tester.getCenter(
        find.byWidgetPredicate(
          (widget) =>
              widget is SvgPicture &&
              widget.bytesLoader is SvgAssetLoader &&
              (widget.bytesLoader as SvgAssetLoader).assetName ==
                  'assets/flags/de.svg',
        ),
      );
      final row = find.ancestor(
        of: find.text('آلمان'),
        matching: find.byType(SettingsItemWidget),
      );
      final handle = tester.getCenter(
        find.descendant(
          of: row,
          matching: find.byType(ReorderableDragStartListener),
        ),
      );
      final toggle = tester.getCenter(
        find.descendant(of: row, matching: find.byType(DefyxSwitch)),
      );
      expect(handle.dx, greaterThan(flag.dx));
      expect(flag.dx, greaterThan(name.dx));
      expect(name.dx, greaterThan(toggle.dx));

      // The section header too: title on the right, count and chevron left.
      expect(
        tester.getCenter(find.text('پریمیوم')).dx,
        greaterThan(tester.getCenter(find.text('2 از 2')).dx),
      );
    });

    testWidgets('badges follow the section: a reward the backend marks '
        'isMarket gets none', (tester) async {
      final above = FocusNode();
      addTearDown(above.dispose);
      await pump(
        tester,
        above: above,
        methods: MethodLayout.normalize([
          const SettingsItem(
            id: 'Fast',
            title: 'Fast',
            isEnabled: true,
            isAccessible: true,
            isMarket: true,
            kind: 'market',
          ),
          const SettingsItem(
            id: 'Welcome',
            title: 'Welcome',
            isEnabled: true,
            isAccessible: true,
            isMarket: true,
            kind: 'free_trial',
          ),
        ]),
        expanded: const {'section:rewards': true},
      );
      Finder badge(String path) => find.byWidgetPredicate(
        (widget) =>
            widget is SvgPicture &&
            widget.bytesLoader is SvgAssetLoader &&
            (widget.bytesLoader as SvgAssetLoader).assetName == path,
      );
      expect(find.text('WELCOME'), findsOneWidget);
      // Only the market config has the market badge.
      expect(badge('assets/icons/market.svg'), findsOneWidget);
      expect(
        find.descendant(
          of: find.ancestor(
            of: find.text('WELCOME'),
            matching: find.byType(SettingsItemWidget),
          ),
          matching: badge('assets/icons/market.svg'),
        ),
        findsNothing,
      );
    });
  });
}
