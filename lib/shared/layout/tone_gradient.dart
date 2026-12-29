import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/shared/widgets/gradient_box.dart';
import 'package:flutter/widgets.dart';

/// The look of the screens' background, one per kind of connection state.
enum BackgroundTone {
  readyToConnect,
  connected,
  noInternet,
  error,
  connecting,
  coreDown,
}

/// A box filled with [tone]'s gradient. A new tone blends in as an
/// AnimatedContainer would, but paints through [GradientBox]: a
/// BoxDecoration's gradient costs several window-sized passes a frame on
/// Windows.
class ToneGradientBox extends StatelessWidget {
  const ToneGradientBox({super.key, required this.tone, this.child});

  final BackgroundTone tone;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Gradient?>(
      tween: _GradientTween(end: toneGradient(tone)),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      builder: (context, value, child) =>
          GradientBox(gradient: value!, child: child),
      child: child,
    );
  }
}

/// The screens' background in [tone]: top to bottom.
LinearGradient toneGradient(BackgroundTone tone) {
  switch (tone) {
    case BackgroundTone.connected:
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.topGradient, AppColors.bottomGradientConnected],
        stops: const [0.0, 1.0],
      );
    case BackgroundTone.noInternet:
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.topGradient,
          AppColors.middleGradientNoInternet,
          AppColors.bottomGradientNoInternet,
        ],
        stops: const [0.2, 0.7, 1.0],
      );
    case BackgroundTone.error:
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.topGradient,
          AppColors.middleGradientFailedToConnect,
          AppColors.bottomGradientFailedToConnect,
        ],
        stops: const [0.2, 0.7, 1.0],
      );
    case BackgroundTone.connecting:
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.topGradientConnecting,
          AppColors.middleGradientConnecting,
          AppColors.bottomGradientConnecting,
        ],
        stops: const [0.2, 0.7, 1.0],
      );
    case BackgroundTone.coreDown:
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.topGradient,
          AppColors.middleGradientCoreDown,
          AppColors.bottomGradientCoreDown,
        ],
        stops: const [0.2, 0.7, 1.0],
      );
    case BackgroundTone.readyToConnect:
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.topGradientReadyToConnect,
          AppColors.middleGradient,
          AppColors.bottomGradient,
        ],
        stops: const [0.2, 0.7, 1.0],
      );
  }
}

/// From one gradient to another, as [BoxDecoration.lerp] blends them.
class _GradientTween extends Tween<Gradient?> {
  _GradientTween({super.end});

  @override
  Gradient? lerp(double t) => Gradient.lerp(begin, end, t);
}
