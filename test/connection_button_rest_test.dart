import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_button.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/pulse_rings.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Status extends ConnectionStateNotifier {
  @override
  ConnectionState build() {
    super.build();
    return state = const ConnectionState();
  }

  void show(ConnectionStatus status) => state = ConnectionState(
    status: status,
    connectedAt: status == ConnectionStatus.connected ? DateTime.now() : null,
  );
}

Future<_Status> _pumpButton(WidgetTester tester) async {
  tester.binding.defaultBinaryMessenger.setMockStreamHandler(
    const EventChannel('com.defyx.vpn_events'),
    MockStreamHandler.inline(onListen: (_, _) {}),
  );
  final status = _Status();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [connectionStateProvider.overrideWith(() => status)],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          home: Scaffold(
            body: Center(child: ConnectionButton(onTap: () {})),
          ),
        ),
      ),
    ),
  );
  return status;
}

/// Pumps [time] at 60 Hz and counts the frames in which the pulse moved.
Future<int> _pulseFrames(WidgetTester tester, Duration time) async {
  final pulse = tester.widget<PulseRings>(find.byType(PulseRings)).pulse;
  var frames = 0;
  void count() => frames++;
  pulse.addListener(count);
  final pumps = time.inMilliseconds * 60 ~/ 1000;
  for (var i = 0; i < pumps; i++) {
    await tester.pump(const Duration(microseconds: 16667));
  }
  pulse.removeListener(count);
  return frames;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('on Windows the pulse rests until the status changes', (
    tester,
  ) async {
    final status = await _pumpButton(tester);
    expect(await _pulseFrames(tester, const Duration(seconds: 2)), isPositive);

    await _pulseFrames(tester, const Duration(seconds: 8));
    expect(await _pulseFrames(tester, const Duration(seconds: 5)), 0);
    // Nothing else on the button draws either.
    expect(tester.binding.hasScheduledFrame, isFalse);

    status.show(ConnectionStatus.connected);
    await tester.pump();
    expect(await _pulseFrames(tester, const Duration(seconds: 2)), isPositive);

    // Connected: the timer goes on once a second, the pulse does not.
    await _pulseFrames(tester, const Duration(seconds: 8));
    expect(await _pulseFrames(tester, const Duration(seconds: 5)), 0);

    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
    'elsewhere the pulse goes on',
    (tester) async {
      await _pumpButton(tester);
      await _pulseFrames(tester, const Duration(seconds: 20));
      expect(
        await _pulseFrames(tester, const Duration(seconds: 2)),
        greaterThan(50),
      );
      await tester.pumpWidget(const SizedBox());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
      TargetPlatform.linux,
    }),
  );
}
