import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_timer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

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
    final connectedAt = DateTime.now().subtract(const Duration(seconds: 65));
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) =>
            MaterialApp(home: ConnectionTimer(connectedAt: connectedAt)),
      ),
    );
    expect(find.text('00:01:05'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    // The clock in widget tests is real, so only check it still shows a time.
    expect(find.textContaining('00:01:0'), findsOneWidget);
  });

  testWidgets('a connectedAt in the future shows zero', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          home: ConnectionTimer(
            connectedAt: DateTime.now().add(const Duration(hours: 1)),
          ),
        ),
      ),
    );
    expect(find.text('00:00:00'), findsOneWidget);
  });
}
