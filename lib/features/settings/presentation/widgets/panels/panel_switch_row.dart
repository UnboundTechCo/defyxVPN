import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The space between two switch rows of a panel.
class PanelRowGap extends StatelessWidget {
  const PanelRowGap({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(height: 12.h);
}

/// A switch of a settings panel with its [label], and under the label a
/// [note] with what it can't say. Mirrored in right-to-left languages: the
/// label on the right, the switch on the left.
class PanelSwitchRow extends StatelessWidget {
  const PanelSwitchRow({
    super.key,
    required this.label,
    required this.note,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
  });

  final String label;
  final String note;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// Whether the switch has the focus once the panel is open, for a remote.
  final bool autofocus;

  static TextStyle get labelStyle => TextStyle(
    fontSize: 14.sp,
    fontFamily: AppTheme.fontFamily,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
    letterSpacing: 0.3,
  );

  @override
  Widget build(BuildContext context) {
    // One element for screen readers: the label names the switch.
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _words),
            SizedBox(width: 12.w),
            DefyxSwitch(
              value: value,
              onChanged: onChanged,
              autofocus: autofocus,
            ),
          ],
        ),
      ),
    );
  }

  Widget get _words => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // As high as the switch, so the two stay level.
      ConstrainedBox(
        constraints: BoxConstraints(minHeight: DefyxSwitch.defaultHeight),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(label.toUpperCase(), style: labelStyle),
        ),
      ),
      SizedBox(height: 2.h),
      Text(
        note,
        style: TextStyle(
          fontSize: 12.sp,
          fontFamily: AppTheme.fontFamily,
          color: Colors.grey[600],
          height: 17 / 12,
        ),
      ),
    ],
  );
}
