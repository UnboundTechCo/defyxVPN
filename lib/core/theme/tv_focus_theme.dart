import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';

/// The themes' focus styling on Android TV; nothing changes off TV.
abstract final class TvFocusTheme {
  // On Android TV the focus indicator must be easy to see from the couch.
  // Material's default focus overlay (12% black) is invisible on the app's
  // dark screens, so TV builds use a gold highlight instead.
  static const Color _tvFocusRingColor = Color(0xFFFFD700);
  static const Color _tvFocusFillColor = Color(0x59FFD700);

  static Color? get focusColor => TvSupport.isTv ? _tvFocusFillColor : null;

  /// A 2px gold border while a button is focused on TV. Returns null off TV
  /// so the button styles stay unchanged there.
  static WidgetStateProperty<BorderSide?>? side([BorderSide? unfocused]) {
    if (!TvSupport.isTv) return null;
    return WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? const BorderSide(color: _tvFocusRingColor, width: 2)
          : unfocused,
    );
  }

  static IconButtonThemeData get iconButtonTheme => IconButtonThemeData(
    style: TvSupport.isTv ? ButtonStyle(side: side()) : null,
  );
}
