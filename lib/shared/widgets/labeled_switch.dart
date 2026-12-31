import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// A label and a switch on one row. The label always reads in the
/// language. With [followLocale] the row is mirrored in right-to-left
/// languages too (label on the right, switch on the left); without it the
/// switch stays on the right, as the settings' switches do. A [note] stands
/// under the label, beside the switch.
class LabeledSwitch extends StatelessWidget {
  const LabeledSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.style,
    this.note,
    this.noteStyle,
    this.followLocale = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final TextStyle style;

  /// What the switch does and costs, in [noteStyle].
  final String? note;
  final TextStyle? noteStyle;
  final bool followLocale;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final note = this.note;
    final name = Text(
      label.toUpperCase(),
      textDirection: textDirection,
      style: style,
    );
    final row = Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: note == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Flexible(
            child: note == null
                ? name
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // As high as the switch, so the two stay level.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: DefyxSwitch.defaultHeight,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: 1,
                          heightFactor: 1,
                          child: name,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        note,
                        textDirection: textDirection,
                        style: noteStyle,
                      ),
                    ],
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
