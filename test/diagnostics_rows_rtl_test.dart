// Diagnostics & Experiments rows follow the language: in Persian the label
// is on the right and the switch on the left, in English the other way.
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, TextDirection direction) =>
    tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          home: Directionality(
            textDirection: direction,
            child: Scaffold(
              body: SizedBox(
                width: 300,
                child: DiagnosticsSwitchRow(
                  label: 'Auto Reconnect',
                  value: true,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  double switchX(WidgetTester tester) =>
      tester.getCenter(find.byType(DefyxSwitch)).dx;
  double labelX(WidgetTester tester) =>
      tester.getCenter(find.text('AUTO RECONNECT')).dx;

  testWidgets('right-to-left: label on the right, switch on the left', (
    tester,
  ) async {
    await _pump(tester, TextDirection.rtl);
    expect(switchX(tester), lessThan(labelX(tester)));
  });

  testWidgets('left-to-right: label on the left, switch on the right', (
    tester,
  ) async {
    await _pump(tester, TextDirection.ltr);
    expect(switchX(tester), greaterThan(labelX(tester)));
  });
}
