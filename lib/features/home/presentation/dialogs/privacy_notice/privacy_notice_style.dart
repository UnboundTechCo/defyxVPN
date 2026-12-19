import 'dart:math' as math;

import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Sizes and colours of the privacy notice.
abstract final class PrivacyNoticeStyle {
  // Wide enough for a comfortable line length, never a full-width sheet on
  // tablets, desktop or TV.
  static const double maxWidth = 420;
  // The dialog leaves part of the screen visible, so it reads as a step on
  // top of the app; the notice scrolls inside it. Short screens (landscape
  // TV, small phones) get a floor so the text area is not a sliver.
  static const double maxHeightFraction = 0.75;
  static const double maxHeight = 600;
  static const double minHeight = 460;

  static const Color accent = AppColors.bottomGradientConnected;
  static const Color titleColor = Color(0xDD000000);
  // 6.7:1 and 5.3:1 on white, above the WCAG AA 4.5:1 minimum.
  static const Color bodyColor = Color(0xFF595959);
  static const Color hintColor = Color(0xFF6B6B6B);
  static const Color dividerColor = Color(0xFFE6E6E6);
  static const Color panelColor = Color(0xFFF4F5F6);

  /// The dialog's height limit on a screen [screenHeight] high.
  static double maxDialogHeight(double screenHeight) {
    final floor = math.min(screenHeight * 0.9, minHeight);
    return (screenHeight * maxHeightFraction).clamp(floor, maxHeight);
  }

  /// Body text size on a screen [screenWidth] wide: scales with the phone
  /// width like the rest of the app, but stays readable on small phones and
  /// modest on tablets, desktop and TV.
  static double bodySize(double screenWidth) =>
      (14.0 * screenWidth / 375).clamp(13.5, 16.0).toDouble();
}
