import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/gradient_box.dart';

/// The look of the screens' background, one per kind of connection state.
enum BackgroundTone {
  readyToConnect,
  connected,
  noInternet,
  error,
  connecting,
  coreDown,
}

class MainScreenBackground extends StatelessWidget {
  final Widget child;
  final BackgroundTone tone;

  const MainScreenBackground({
    super.key,
    required this.child,
    required this.tone,
  });

  @override
  Widget build(BuildContext context) {
    final gradient = _getCurrentGradient(tone);
    final bottomBrightness = ThemeData.estimateBrightnessForColor(
      gradient.colors.last,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightSystemBarIcons.copyWith(
        systemNavigationBarIconBrightness: bottomBrightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        extendBody: true,
        // Blends into a new tone as an AnimatedContainer would, but paints
        // through GradientBox: a BoxDecoration's gradient costs several
        // window-sized passes a frame on Windows.
        body: TweenAnimationBuilder<Gradient?>(
          tween: _GradientTween(end: gradient),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          builder: (context, value, child) =>
              GradientBox(gradient: value!, child: child),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }

  LinearGradient _getCurrentGradient(BackgroundTone tone) {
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
}

/// From one gradient to another, as [BoxDecoration.lerp] blends them.
class _GradientTween extends Tween<Gradient?> {
  _GradientTween({super.end});

  @override
  Gradient? lerp(double t) => Gradient.lerp(begin, end, t);
}
