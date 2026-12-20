import 'package:defyx_vpn/features/speed_test/application/speed_test_provider.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_state.dart';
import 'package:defyx_vpn/features/speed_test/domain/speed_test_result.dart';
import 'package:defyx_vpn/features/speed_test/presentation/widgets/speed_test_content.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

/// A speed test whose state the test sets.
class _FakeSpeedTest extends SpeedTestNotifier {
  @override
  SpeedTestState build() => const SpeedTestState(step: SpeedTestStep.download);

  void set(SpeedTestState next) => state = next;
}

void main() {
  setUp(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    for (final channel in [
      'com.defyx.vpn_events',
      'dev.fluttercommunity.plus/charging',
    ]) {
      messenger.setMockStreamHandler(
        EventChannel(channel),
        MockStreamHandler.inline(onListen: (_, _) {}),
      );
    }
  });

  testWidgets('a failed test is told in the app toast', (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final fake = _FakeSpeedTest();
    late AppLocalizations l10n;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [speedTestProvider.overrideWith(() => fake)],
        child: ToastificationWrapper(
          child: ScreenUtilInit(
            designSize: const Size(393, 852),
            builder: (_, _) => MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Consumer(
                builder: (context, ref, _) {
                  l10n = AppLocalizations.of(context);
                  return Scaffold(
                    body: SpeedTestContent(
                      state: ref.watch(speedTestProvider),
                      connectionStatus: ConnectionStatus.connected,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(DefyxToast), findsNothing);

    fake.set(
      const SpeedTestState(
        step: SpeedTestStep.ready,
        errorType: SpeedTestErrorType.testFailed,
      ),
    );
    // The toast's entrance.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(
      find.descendant(
        of: find.byType(DefyxToast),
        matching: find.text(l10n.speedTestFailed),
      ),
      findsOneWidget,
    );

    // It closes by itself.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.byType(DefyxToast), findsNothing);
  });
}
