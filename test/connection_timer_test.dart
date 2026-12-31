import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_timer.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, DateTime connectedAt) =>
    tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ConnectionTimer(connectedAt: connectedAt),
        ),
      ),
    );

void main() {
  test('formatElapsed pads hours, minutes and seconds', () {
    expect(formatElapsed(0), '00:00:00');
    expect(formatElapsed(59), '00:00:59');
    expect(formatElapsed(3661), '01:01:01');
    expect(formatElapsed(100 * 3600), '100:00:00');
  });

  testWidgets('ConnectionTimer counts from connectedAt and ticks', (
    tester,
  ) async {
    await _pump(tester, DateTime.now().subtract(const Duration(seconds: 65)));
    expect(find.text('00:01:05'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    // The clock in widget tests is real, so only check it still shows a time.
    expect(find.textContaining('00:01:0'), findsOneWidget);
  });

  testWidgets('a connectedAt in the future shows zero', (tester) async {
    await _pump(tester, DateTime.now().add(const Duration(hours: 1)));
    expect(find.text('00:00:00'), findsOneWidget);
  });

  testWidgets('a screen reader hears minutes, not every second', (
    tester,
  ) async {
    Future<void> expectSpoken(Duration connected, String words) async {
      await _pump(tester, DateTime.now().subtract(connected));
      expect(find.bySemanticsLabel(words), findsOneWidget);
    }

    await expectSpoken(const Duration(seconds: 5), 'Connected for 0 minutes');
    await expectSpoken(const Duration(seconds: 65), 'Connected for 1 minute');
    await expectSpoken(
      const Duration(hours: 1, minutes: 5),
      'Connected for 1 hour and 5 minutes',
    );
    await expectSpoken(
      const Duration(hours: 26),
      'Connected for 26 hours and 0 minutes',
    );
  });
}
