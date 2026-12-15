import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';

/// AppButton's height, padding, text and loader size for one size.
class AppButtonMetrics {
  final double verticalPadding;
  final double fontSize;
  final FontWeight fontWeight;
  final double loaderSize;
  final double height;

  const AppButtonMetrics({
    required this.verticalPadding,
    required this.fontSize,
    required this.fontWeight,
    required this.loaderSize,
    required this.height,
  });

  static AppButtonMetrics of(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return AppButtonMetrics(
          verticalPadding: 11,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          loaderSize: 16,
          height: 36,
        );

      case AppButtonSize.medium:
        return AppButtonMetrics(
          verticalPadding: 15,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          loaderSize: 18,
          height: 46,
        );
    }
  }

  /// The corner radius, before scaling, for [round].
  static double radiusOf(AppButtonRound? round) {
    switch (round) {
      case AppButtonRound.none:
        return 0;
      case AppButtonRound.small:
        return 4;
      case AppButtonRound.medium:
        return 8;
      case AppButtonRound.circle:
        return 50;
      default:
        return 8;
    }
  }
}
