import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The size of the floating nav bar (app/shell/navbar), which the screens
/// under it leave room for.
abstract final class NavBarMetrics {
  static const double bottomPadding = 20;
  static const double infoButtonSize = 60;
  static const double infoButtonMargin = 24;
  static const double barWidth = 230;
  static const double barToInfoButtonGap = 22;

  /// Where the bar starts in a row [width] wide: centred, unless that would
  /// bring it closer than [barToInfoButtonGap] to the info button.
  static double barLeft(double width) {
    final bar = barWidth.w;
    final centered = (width - bar) / 2;
    final besideInfoButton =
        width -
        infoButtonMargin.w -
        infoButtonSize.w -
        barToInfoButtonGap.w -
        bar;
    return math.max(0.0, math.min(centered, besideInfoButton));
  }

  static double barHeight(TargetPlatform platform) =>
      (platform == TargetPlatform.iOS || platform == TargetPlatform.android)
      ? 65.h
      : 75.h;

  /// The height at the bottom of the screen covered by the floating nav bar.
  ///
  /// Used to keep D-pad-focused content from scrolling behind the bar. Reads
  /// the [MediaQuery] without registering a dependency, so it is safe to call
  /// outside of build.
  static double coveredHeight(BuildContext context) {
    final media = context.getInheritedWidgetOfExactType<MediaQuery>()?.data;
    final barHeight = math.max(
      NavBarMetrics.barHeight(defaultTargetPlatform),
      infoButtonSize.w,
    );
    return (media?.padding.bottom ?? 0) + bottomPadding.h + barHeight;
  }
}
