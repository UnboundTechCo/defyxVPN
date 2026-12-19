import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';

/// The look of the screens' background, one per kind of connection state.
enum BackgroundTone {
  readyToConnect,
  connected,
  noInternet,
  error,
  connecting,
  coreDown,

  /// The Insights screen's own, whatever the connection's state.
  insights,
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
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
          width: double.infinity,
          decoration: BoxDecoration(gradient: gradient),
          child: child,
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
      case BackgroundTone.insights:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.topGradient,
            AppColors.topGradient,
            AppColors.bottomGradientInsights,
          ],
          stops: [0.0, 0.3, 1.0],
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
