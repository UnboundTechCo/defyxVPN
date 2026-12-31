import 'package:defyx_vpn/core/tv/tv_keyboard_helper.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DefyxSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool enabled;
  final double? width;
  final double? height;

  /// Set to false when the switch sits inside a row that is itself the D-pad
  /// focus stop (the row toggles the switch), so the row stays a single stop.
  final bool focusable;

  /// Whether it takes the focus when it appears, for a remote.
  final bool autofocus;

  /// What it switches, for screen readers; leave it out where the label
  /// beside it is merged with it.
  final String? semanticLabel;

  const DefyxSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.enabled = true,
    this.width,
    this.height,
    this.focusable = true,
    this.autofocus = false,
    this.semanticLabel,
  });

  static double get defaultHeight => 24.h;

  /// Holding OK switches once, as with every control (TvFocusable), and not
  /// at all when the key was pressed on the row that opened this.
  static KeyEventResult _ignoreHeldKey(FocusNode _, KeyEvent event) =>
      event is KeyRepeatEvent && TvKeyboardHelper.isActivationKey(event)
      ? KeyEventResult.handled
      : KeyEventResult.ignored;

  @override
  Widget build(BuildContext context) {
    final label = semanticLabel;
    final control = SizedBox(
      width: width ?? 48.w,
      height: height ?? defaultHeight,
      child: ExcludeFocus(
        excluding: !focusable,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onKeyEvent: _ignoreHeldKey,
            child: CupertinoSwitch(
              value: value,
              onChanged: enabled ? onChanged : null,
              activeTrackColor: const Color(0xFF00D4AA),
              inactiveTrackColor: const Color(0x60767680),
              thumbColor: Colors.white,
              focusColor: TvFocusable.focusRingColor,
              autofocus: autofocus,
            ),
          ),
        ),
      ),
    );
    if (label == null) return control;
    return MergeSemantics(
      child: Semantics(label: label, child: control),
    );
  }
}
