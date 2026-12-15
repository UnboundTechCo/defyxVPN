import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:defyx_vpn/core/theme/app_colors.dart';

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
    return Scaffold(
      extendBody: true,
      appBar: tone == BackgroundTone.connected
          ? AppBar(
              backgroundColor: Colors.black,
              elevation: 0,
              systemOverlayStyle: SystemUiOverlayStyle.light,
              toolbarHeight: 0,
            )
          : null,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        width: double.infinity,
        decoration: BoxDecoration(gradient: _getCurrentGradient(tone)),
        child: child,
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
