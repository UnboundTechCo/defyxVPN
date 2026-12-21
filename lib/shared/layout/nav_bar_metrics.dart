import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The size of the floating nav bar (app/shell/navbar, Figma "NavMenu
/// v2"), which the screens under it leave room for.
abstract final class NavBarMetrics {
  static const double bottomPadding = 20;
  static const double infoButtonSize = 66;

  /// The info button's distance from the right edge, and the bar's least
  /// distance from the left edge.
  static const double infoButtonMargin = 24;
  static const double barToInfoButtonGap = 15;

  /// Inside the bar while VPN is selected, left to right: [barPadding], the
  /// VPN pill, [pillGap], one slot per icon tab (preferences, Insights,
  /// speed test, Premium) and [barPadding] again. While another tab is
  /// selected, the VPN tab folds into an icon tab and all of them share the
  /// inside equally. Without Insights the other tabs share its slot.
  static const double barPadding = 9;
  static const double pillWidth = 85;
  static const double pillGap = 9;
  static const double iconSlotWidth = 38;
  static const int designIconTabs = 4;
  static int get iconTabs => AppFeatures.insights ? 4 : 3;

  /// How long the VPN pill takes to open or fold into an icon tab.
  static const Duration pillMotion = Duration(milliseconds: 250);

  /// The VPN tab's width in a bar whose inside is [inner] wide: the pill
  /// while VPN is selected ([expansion] 1), one of the equal slots while
  /// another tab is ([expansion] 0), and in between as it changes.
  static double vpnTabWidth(double inner, double expansion) =>
      lerpDouble(inner / (iconTabs + 1), pillWidth.w, expansion)!;

  /// The space after the VPN tab: [pillGap] beside the pill, none when the
  /// VPN tab is an icon tab like the others.
  static double vpnTabGap(double expansion) => pillGap.w * expansion;

  /// As designed: 264, which with both margins, the gap and the info button
  /// fills a 393-wide phone.
  static const double barWidth =
      barPadding +
      pillWidth +
      pillGap +
      iconSlotWidth * designIconTabs +
      barPadding;

  /// Whether the app offers the Defyx Assistant entry point.
  static bool get assistantEnabled => AppFeatures.assistant;

  /// The Defyx Assistant's round button, over the info button on the home
  /// screen. Not on TV, where support is the ticket form on the website.
  static bool get hasAssistantButton => assistantEnabled && !TvSupport.isTv;
  static const double assistantButtonSize = infoButtonSize;
  static const double assistantButtonGap = 16;

  /// The space between the assistant button and what sits beside it.
  static const double assistantButtonClearance = 12;

  /// The bar's width in a row [width] wide: as designed, but narrower where
  /// the row is narrower than the screen it was scaled for (side insets in
  /// landscape), so it keeps its margins and never meets the info button.
  /// Its icon slots share what the pill leaves.
  static double barWidthIn(double width) {
    final room =
        width -
        2 * infoButtonMargin.w -
        infoButtonSize.w -
        barToInfoButtonGap.w;
    return math.max(0.0, math.min(barWidth.w, room));
  }

  /// Where the bar starts in a row [width] wide: centred, unless that would
  /// bring it closer than [barToInfoButtonGap] to the info button.
  static double barLeft(double width) {
    final bar = barWidthIn(width);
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
      ? 66.h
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

  /// From the bottom of the screen to the middle of the bar, where what
  /// tucks under the bar (the config navigator) ends.
  static double barMiddle(BuildContext context) =>
      coveredHeight(context) -
      math.max(barHeight(defaultTargetPlatform), infoButtonSize.w) / 2;

  /// From the bottom of the screen to the bar's top edge.
  static double barTop(BuildContext context) =>
      barMiddle(context) + barHeight(defaultTargetPlatform) / 2;

  /// From the bottom of the screen to the assistant button's lower edge.
  static double assistantButtonBottom(BuildContext context) =>
      coveredHeight(context) + assistantButtonGap.h;

  /// How far over the nav bar the assistant button reaches.
  static double get assistantButtonReach =>
      assistantButtonGap.h + assistantButtonSize.w;

  /// The strip at the right of the screen that the assistant button keeps
  /// for itself: what sits beside it ends this far from the right edge.
  static double get assistantButtonStrip =>
      infoButtonMargin.w + assistantButtonSize.w + assistantButtonClearance.w;
}
