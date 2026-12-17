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
  static const double itemSize = 55;

  /// With a fifth button (the Assistant, not on TV) the buttons shrink and
  /// the bar moves closer to the info button, to fit a phone.
  static const double wideBarWidth = 268;
  static const double wideBarToInfoButtonGap = 16;
  static const double wideItemSize = 50;

  static double barWidthFor(int items) => items > 4 ? wideBarWidth : barWidth;

  static double itemSizeFor(int items) => items > 4 ? wideItemSize : itemSize;

  /// Where a bar of [items] buttons starts in a row [width] wide: centred,
  /// unless that would bring it too close to the info button.
  static double barLeft(double width, {int items = 4}) {
    final bar = barWidthFor(items).w;
    final gap = items > 4 ? wideBarToInfoButtonGap : barToInfoButtonGap;
    final centered = (width - bar) / 2;
    final besideInfoButton =
        width - infoButtonMargin.w - infoButtonSize.w - gap.w - bar;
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
