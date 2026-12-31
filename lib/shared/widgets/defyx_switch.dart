import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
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
    this.semanticLabel,
  });

  static double get defaultHeight => 24.h;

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
          child: CupertinoSwitch(
            value: value,
            onChanged: enabled ? onChanged : null,
            activeTrackColor: const Color(0xFF00D4AA),
            inactiveTrackColor: const Color(0x60767680),
            thumbColor: Colors.white,
            focusColor: TvFocusable.focusRingColor,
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
