// Premium's badge says what it is, so a Premium plan or method has no info
// icon beside its name. The locations inside a plan keep theirs, which open
// their usage, and so do market methods.

import 'package:defyx_vpn/core/theme/app_icon_paths.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/connection_methods/method_plan_header.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/method_sections_pump.dart';

final _infoIcon = find.byWidgetPredicate(
  (w) =>
      w is SvgPicture &&
      w.bytesLoader is SvgAssetLoader &&
      (w.bytesLoader as SvgAssetLoader).assetName == AppIconPaths.infoPath,
);

SettingsItem _method(String title, String kind, {String? country}) =>
    SettingsItem(
      id: title,
      title: title,
      isEnabled: true,
      isAccessible: true,
      kind: kind,
      description: 'About $title',
      planId: country == null ? null : 'g',
      planName: country == null ? null : 'Gold',
      country: country,
    );

Finder _iconIn(Finder row) => find.descendant(of: row, matching: _infoIcon);

Finder _row(String title) => find.byWidgetPredicate(
  (w) => w is SettingsItemWidget && w.item.title == title,
);

void main() {
  testWidgets('a Premium plan has no info icon; its locations keep theirs', (
    tester,
  ) async {
    final above = FocusNode();
    addTearDown(above.dispose);
    await pumpMethodSections(
      tester,
      above: above,
      methods: [
        _method('Gold DE', 'premium', country: 'DE'),
        _method('Gold NL', 'premium', country: 'NL'),
      ],
    );
    expect(find.byType(MethodPlanHeader), findsOneWidget);
    expect(_iconIn(find.byType(MethodPlanHeader)), findsNothing);
    expect(_iconIn(_row('Gold DE')), findsOneWidget);
    expect(_iconIn(_row('Gold NL')), findsOneWidget);
  });

  testWidgets('a lone Premium method has none either; a market one does', (
    tester,
  ) async {
    final above = FocusNode();
    addTearDown(above.dispose);
    await pumpMethodSections(
      tester,
      above: above,
      methods: [_method('Solo', 'premium'), _method('Fast', 'market')],
      expanded: const {'section:market': true, 'section:premium': true},
    );
    expect(_row('Solo'), findsOneWidget);
    expect(_iconIn(_row('Solo')), findsNothing);
    expect(_iconIn(_row('Fast')), findsOneWidget);
  });
}
