import 'package:defyx_vpn/shared/widgets/low_frame_rate_ticker.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// One frame at 60 Hz.
const _frame = Duration(microseconds: 16667);

Future<void> _pumpFrames(WidgetTester tester, int frames) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(_frame);
  }
}

void main() {
  testWidgets('ticks decorativeFramesPerSecond times a second', (tester) async {
    var lowRateTicks = 0;
    var displayRateTicks = 0;
    final lowRate = LowFrameRateTicker((_) => lowRateTicks++);
    final displayRate = Ticker((_) => displayRateTicks++);
    addTearDown(lowRate.dispose);
    addTearDown(displayRate.dispose);

    lowRate.start();
    displayRate.start();
    await _pumpFrames(tester, 120); // Two seconds.
    lowRate.stop();
    displayRate.stop();

    expect(displayRateTicks, 120);
    expect(
      lowRateTicks,
      inInclusiveRange(
        2 * decorativeFramesPerSecond - 1,
        2 * decorativeFramesPerSecond + 1,
      ),
    );
  });

  testWidgets('reports the real time elapsed', (tester) async {
    var elapsed = Duration.zero;
    final ticker = LowFrameRateTicker((value) => elapsed = value);
    addTearDown(ticker.dispose);

    ticker.start();
    await _pumpFrames(tester, 60); // One second.
    ticker.stop();

    // The last tick came at most one slot before the last frame.
    expect(
      elapsed.inMilliseconds,
      inInclusiveRange(1000 - 1000 ~/ decorativeFramesPerSecond - 17, 1000),
    );
  });

  testWidgets('stops ticking when stopped or muted, leaving no timer', (
    tester,
  ) async {
    var ticks = 0;
    final ticker = LowFrameRateTicker((_) => ticks++);
    addTearDown(ticker.dispose);

    ticker.start();
    await _pumpFrames(tester, 10);

    // Muted: a tick waiting for its slot is dropped.
    ticker.muted = true;
    final whenMuted = ticks;
    await _pumpFrames(tester, 30);
    expect(ticks, whenMuted);

    ticker.muted = false;
    await _pumpFrames(tester, 30);
    expect(ticks, greaterThan(whenMuted));

    // Stopped right after a tick, while the next one waits for its slot.
    ticker.stop();
    final whenStopped = ticks;
    await _pumpFrames(tester, 30);
    expect(ticks, whenStopped);
    // testWidgets fails the test if a timer is still pending here.
  });

  testWidgets('the mixin mutes its ticker while TickerMode is off', (
    tester,
  ) async {
    final enabled = ValueNotifier<bool>(true);
    addTearDown(enabled.dispose);
    var ticks = 0;

    await tester.pumpWidget(
      ValueListenableBuilder<bool>(
        valueListenable: enabled,
        builder: (context, value, child) =>
            TickerMode(enabled: value, child: child!),
        child: _Pulse(onTick: () => ticks++),
      ),
    );
    await _pumpFrames(tester, 30);
    expect(ticks, greaterThan(0));

    enabled.value = false;
    await tester.pump();
    final whenOff = ticks;
    await _pumpFrames(tester, 30);
    expect(ticks, whenOff);

    enabled.value = true;
    await _pumpFrames(tester, 30);
    expect(ticks, greaterThan(whenOff));

    // Disposing the controller with the widget leaves no timer behind.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the mixin rests while the app is not in front', (tester) async {
    final binding = tester.binding;
    addTearDown(
      () => binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed),
    );
    var ticks = 0;

    await tester.pumpWidget(_Pulse(onTick: () => ticks++));
    await _pumpFrames(tester, 30);
    expect(ticks, greaterThan(0));

    // Another window has the focus: frames still come, the pulse waits.
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    final whenAway = ticks;
    await _pumpFrames(tester, 30);
    expect(ticks, whenAway);

    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await _pumpFrames(tester, 30);
    expect(ticks, greaterThan(whenAway));

    await tester.pumpWidget(const SizedBox());
  });
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.onTick});

  final VoidCallback onTick;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse>
    with LowFrameRateTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: lowFrameRateVsync,
    duration: const Duration(seconds: 1),
  )..addListener(widget.onTick);

  @override
  void initState() {
    super.initState();
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}
