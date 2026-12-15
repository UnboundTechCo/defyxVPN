import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_palette.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_size.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('enabled variants', () {
    const primary = AppButtonPalette(
      AppButtonVariant.primary,
      isDisabled: false,
    );
    expect(primary.background, const Color(0xFF21AD86));
    expect(primary.text, Colors.white);
    expect(primary.border, Colors.transparent);

    const outline = AppButtonPalette(
      AppButtonVariant.outline,
      isDisabled: false,
    );
    expect(outline.background, Colors.transparent);
    expect(outline.text, const Color(0xFF2563EB));
    expect(outline.border, const Color(0xFF2563EB));
  });

  test('disabled buttons are grey, outlines keep a light border', () {
    for (final variant in AppButtonVariant.values) {
      final palette = AppButtonPalette(variant, isDisabled: true);
      expect(palette.text, const Color(0xFF9E9E9E));
      expect(palette.loader, const Color(0xFF9E9E9E));
    }
    const tertiary = AppButtonPalette(
      AppButtonVariant.tertiary,
      isDisabled: true,
    );
    expect(tertiary.background, Colors.transparent);
    expect(tertiary.border, const Color(0xFFD1D1D1));
    expect(
      const AppButtonPalette(
        AppButtonVariant.blue,
        isDisabled: true,
      ).background,
      const Color(0xFFEAEAEA),
    );
  });

  test('sizes and corner radii', () {
    expect(AppButtonMetrics.of(AppButtonSize.small).height, 36);
    expect(AppButtonMetrics.of(AppButtonSize.medium).height, 46);
    expect(AppButtonMetrics.radiusOf(null), 8);
    expect(AppButtonMetrics.radiusOf(AppButtonRound.circle), 50);
    expect(AppButtonMetrics.radiusOf(AppButtonRound.none), 0);
  });
}
