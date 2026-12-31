import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A label and a switch on one row. The label always reads in the
/// language. With [followLocale] the row is mirrored in right-to-left
/// languages too (label on the right, switch on the left); without it the
/// switch stays on the right, as the settings' switches do.
class LabeledSwitch extends StatelessWidget {
  const LabeledSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.style,
    this.followLocale = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final TextStyle style;
  final bool followLocale;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label.toUpperCase(),
              textDirection: textDirection,
              style: style,
            ),
          ),
          SizedBox(width: 12.w),
          DefyxSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
    // One element for screen readers: the label names the switch.
    if (followLocale) return MergeSemantics(child: row);
    return MergeSemantics(
      child: Directionality(textDirection: TextDirection.ltr, child: row),
    );
  }
}
