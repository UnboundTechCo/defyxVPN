import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Frames a second for the app's endless decorative animations: the pulse
/// around the connect button, the arrow on in-house ads, the speed test's
/// grid and start button.
///
/// While one of them runs and nothing else moves, it alone makes the app draw
/// frames, at the display's rate: 60 to 240 a second, each one building and
/// rasterizing the whole screen for a faint line that moved about a pixel.
/// These animations are slow; at this rate they look the same and cost a half
/// to an eighth as much.
const int decorativeFramesPerSecond = 30;

/// A [Ticker] that ticks at most [decorativeFramesPerSecond] times a second.
///
/// Its first tick comes with the next frame, as usual. Each later one comes
/// with the first frame after the next slot of the frames' own clock, which
/// all such tickers share: two of them running together share their frames
/// instead of adding theirs up. The time it reports is still the real one: an
/// animation keeps its speed and only shows fewer steps.
class LowFrameRateTicker extends Ticker {
  LowFrameRateTicker(super.onTick, {super.debugLabel});

  static const int _slotMicroseconds =
      Duration.microsecondsPerSecond ~/ decorativeFramesPerSecond;

  Timer? _wait;

  @override
  void scheduleTick({bool rescheduling = false}) {
    if (!rescheduling) {
      super.scheduleTick();
      return;
    }
    // Rescheduling happens in the frame of the tick just made.
    final frame =
        SchedulerBinding.instance.currentSystemFrameTimeStamp.inMicroseconds;
    final untilNextSlot = _slotMicroseconds - frame % _slotMicroseconds;
    _wait = Timer(Duration(microseconds: untilNextSlot), () {
      _wait = null;
      // Muted or stopped meanwhile: unscheduleTick cancels this timer, but
      // check anyway. Not "rescheduling": that is only for a frame callback
      // registering itself again from within, which this no longer is.
      if (shouldScheduleTick) super.scheduleTick();
    });
  }

  @override
  void unscheduleTick() {
    _wait?.cancel();
    _wait = null;
    super.unscheduleTick();
  }

  @override
  void dispose() {
    _wait?.cancel();
    _wait = null;
    super.dispose();
  }
}

/// Gives a [State] one [LowFrameRateTicker], through [lowFrameRateVsync], for
/// the controller of an endless decorative animation.
///
/// Like the tickers of [SingleTickerProviderStateMixin], it is muted while
/// [TickerMode] is off (e.g. another page covers this one). It also rests
/// while the app is not in front ([AppLifecycleState.resumed]): on a desktop
/// that is while another window has the focus, when the app's own window can
/// still show, and with nobody watching it the animation kept the GPU drawing
/// (on macOS a third of the app's memory and nearly all its idle CPU). It can
/// be mixed in next to [TickerProviderStateMixin] for the State's other
/// animations, which keep the display's rate.
mixin LowFrameRateTickerProviderStateMixin<T extends StatefulWidget>
    on State<T> {
  LowFrameRateTicker? _lowFrameRateTicker;
  ValueListenable<TickerModeData>? _lowFrameRateTickerMode;
  AppLifecycleListener? _lowFrameRateLifecycle;

  /// The vsync for the State's one decorative [AnimationController].
  TickerProvider get lowFrameRateVsync => _LowFrameRateVsync(this);

  Ticker _createLowFrameRateTicker(TickerCallback onTick) {
    assert(
      _lowFrameRateTicker == null,
      '$runtimeType made a second low frame rate ticker: there is one per '
      'State.',
    );
    final ticker = _lowFrameRateTicker = LowFrameRateTicker(
      onTick,
      debugLabel: kDebugMode ? 'created by ${describeIdentity(this)}' : null,
    );
    _lowFrameRateLifecycle = AppLifecycleListener(
      onStateChange: (_) => _updateLowFrameRateTicker(),
    );
    _updateLowFrameRateTickerMode();
    _updateLowFrameRateTicker();
    return ticker;
  }

  @override
  void activate() {
    super.activate();
    // There may be a new TickerMode above.
    _updateLowFrameRateTickerMode();
    _updateLowFrameRateTicker();
  }

  @override
  void dispose() {
    _lowFrameRateTickerMode?.removeListener(_updateLowFrameRateTicker);
    _lowFrameRateTickerMode = null;
    _lowFrameRateLifecycle?.dispose();
    _lowFrameRateLifecycle = null;
    super.dispose();
  }

  void _updateLowFrameRateTicker() {
    final ticker = _lowFrameRateTicker;
    final mode = _lowFrameRateTickerMode?.value;
    if (ticker == null || mode == null) return;
    ticker
      ..muted = !mode.enabled || !_appInFront
      ..forceFrames = mode.forceFrames;
  }

  /// Unknown counts as in front: the platform may not have told yet.
  static bool get _appInFront =>
      switch (WidgetsBinding.instance.lifecycleState) {
        null || AppLifecycleState.resumed => true,
        _ => false,
      };

  void _updateLowFrameRateTickerMode() {
    final notifier = TickerMode.getValuesNotifier(context);
    if (notifier == _lowFrameRateTickerMode) return;
    _lowFrameRateTickerMode?.removeListener(_updateLowFrameRateTicker);
    notifier.addListener(_updateLowFrameRateTicker);
    _lowFrameRateTickerMode = notifier;
  }
}

class _LowFrameRateVsync implements TickerProvider {
  const _LowFrameRateVsync(this._state);

  final LowFrameRateTickerProviderStateMixin _state;

  @override
  Ticker createTicker(TickerCallback onTick) =>
      _state._createLowFrameRateTicker(onTick);
}
