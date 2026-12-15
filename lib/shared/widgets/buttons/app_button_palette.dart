import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';

/// AppButton's colours for a variant, enabled or disabled.
class AppButtonPalette {
  const AppButtonPalette(this.variant, {required this.isDisabled});

  final AppButtonVariant variant;
  final bool isDisabled;

  Color get background {
    if (isDisabled) {
      switch (variant) {
        case AppButtonVariant.outline:
        case AppButtonVariant.tertiary:
          return Colors.transparent;

        case AppButtonVariant.primary:
        case AppButtonVariant.secondary:
        case AppButtonVariant.blue:
        case AppButtonVariant.error:
          return const Color(0xFFEAEAEA);
      }
    }

    switch (variant) {
      case AppButtonVariant.primary:
        return const Color(0xFF21AD86);

      case AppButtonVariant.secondary:
        return const Color(0xFFEAEAEA);

      case AppButtonVariant.outline:
      case AppButtonVariant.tertiary:
        return Colors.transparent;

      case AppButtonVariant.blue:
        return const Color(0xFF2563EB);
      case AppButtonVariant.error:
        return const Color(0xFFEF4444);
    }
  }

  Color get text {
    if (isDisabled) {
      return const Color(0xFF9E9E9E);
    }

    switch (variant) {
      case AppButtonVariant.primary:
        return Colors.white;

      case AppButtonVariant.secondary:
      case AppButtonVariant.tertiary:
        return const Color(0xFF4B4B4B);
      case AppButtonVariant.blue:
        return Colors.white;
      case AppButtonVariant.outline:
        return const Color(0xFF2563EB);
      case AppButtonVariant.error:
        return Colors.white;
    }
  }

  Color get loader {
    if (isDisabled) {
      return const Color(0xFF9E9E9E);
    }

    switch (variant) {
      case AppButtonVariant.primary:
        return Colors.white;
      case AppButtonVariant.secondary:
        return const Color(0xFF4B4B4B);
      case AppButtonVariant.tertiary:
        return const Color(0xFF9E9E9E);
      case AppButtonVariant.blue:
        return Colors.white;
      case AppButtonVariant.outline:
        return const Color(0xFF2563EB);
      case AppButtonVariant.error:
        return Colors.white;
    }
  }

  Color get border {
    if (isDisabled) {
      switch (variant) {
        case AppButtonVariant.outline:
        case AppButtonVariant.tertiary:
          return const Color(0xFFD1D1D1);

        case AppButtonVariant.primary:
        case AppButtonVariant.secondary:
        case AppButtonVariant.blue:
        case AppButtonVariant.error:
          return Colors.transparent;
      }
    }

    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.secondary:
        return Colors.transparent;

      case AppButtonVariant.tertiary:
        return const Color(0xFFEAEAEA);
      case AppButtonVariant.blue:
        return Colors.transparent;
      case AppButtonVariant.outline:
        return const Color(0xFF2563EB);
      case AppButtonVariant.error:
        return Colors.transparent;
    }
  }
}
