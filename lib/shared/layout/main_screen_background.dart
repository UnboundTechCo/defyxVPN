import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/layout/tone_gradient.dart';

export 'package:defyx_vpn/shared/layout/tone_gradient.dart' show BackgroundTone;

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
    final bottomBrightness = ThemeData.estimateBrightnessForColor(
      toneGradient(tone).colors.last,
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightSystemBarIcons.copyWith(
        systemNavigationBarIconBrightness: bottomBrightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        extendBody: true,
        body: ToneGradientBox(
          tone: tone,
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
