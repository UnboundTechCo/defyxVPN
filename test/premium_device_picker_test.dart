// The device counts of a plan: three in a row, all as wide as each other,
// white with a grey border, which turns blue on the chosen one.
import 'package:defyx_vpn/features/premium/data/dtos/device_pricing_dto.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_device_picker.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/premium_device_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/premium_page_harness.dart';

List<DeviceOption> _options(int count) => [
  for (var i = 1; i <= count; i++)
    DeviceOption(
      devices: i,
      dataVolumeGb: i * 380,
      price: i.toDouble(),
      internationalPrice: i * 1.5,
    ),
];

void main() {
  Future<void> pump(
    WidgetTester tester, {
    required int count,
    int? selected,
    String language = 'en',
  }) => pumpPremiumPage(
    tester,
    Scaffold(
      backgroundColor: Colors.white,
      body: PremiumDevicePicker(
        options: _options(count),
        selected: selected,
        onSelect: (_) {},
      ),
    ),
    locale: Locale(language),
  );

  List<Rect> tiles(WidgetTester tester) => [
    for (final tile in tester.widgetList(find.byType(PremiumDeviceTile)))
      tester.getRect(find.byWidget(tile)),
  ];

  for (final language in ['en', 'fa']) {
    testWidgets('three in a row, in the reading direction, $language', (
      tester,
    ) async {
      await pump(tester, count: 5, language: language);
      final at = tiles(tester);
      expect(at, hasLength(5));
      expect({for (final tile in at.take(3)) tile.top}, hasLength(1));
      expect({for (final tile in at.take(3)) tile.height}, hasLength(1));
      expect(at[3].top, greaterThan(at[0].bottom));
      expect(at[4].top, at[3].top);
      for (final tile in at) {
        expect(tile.width, closeTo(at[0].width, 0.01));
      }
      expect(at[3].left, closeTo(at[0].left, 0.01));
      expect(
        language == 'fa' ? at[0].left > at[1].left : at[0].left < at[1].left,
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('only the border tells the chosen one', (tester) async {
    await pump(tester, count: 3, selected: 2);
    await tester.pumpAndSettle();
    BoxDecoration look(int i) =>
        tester
                .widget<AnimatedContainer>(
                  find.descendant(
                    of: find.byType(PremiumDeviceTile).at(i),
                    matching: find.byType(AnimatedContainer),
                  ),
                )
                .decoration!
            as BoxDecoration;
    Color border(int i) => (look(i).border! as Border).top.color;
    expect(border(0), const Color(0xFFD8D8D8));
    expect(border(1), const Color(0xFF1849D6));
    expect(look(0).color, Colors.white);
    expect(look(1).color, Colors.white);
    expect(find.text('1,140 GB'), findsOneWidget);
  });
}
