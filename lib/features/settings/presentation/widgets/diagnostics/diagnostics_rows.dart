import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The label style of the Diagnostics & Experiments rows.
TextStyle diagnosticsLabelStyle() => TextStyle(
  fontSize: 14.sp,
  fontFamily: AppTheme.fontFamily,
  fontWeight: FontWeight.w600,
  color: Colors.black87,
  letterSpacing: 0.3,
);

/// A labelled switch. The switch stays on the right in every language, as
/// switches do across the app; the label follows the locale.
class DiagnosticsSwitchRow extends StatelessWidget {
  const DiagnosticsSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 6.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label.toUpperCase(),
                textDirection: textDirection,
                style: diagnosticsLabelStyle(),
              ),
            ),
            SizedBox(width: 12.w),
            DefyxSwitch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Opens the app logs.
class DiagnosticsAppLogsRow extends ConsumerWidget {
  const DiagnosticsAppLogsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return TvFocusRing(
      borderRadius: BorderRadius.circular(6.r),
      ringOutset: 4,
      child: InkWell(
        onTap: () => ref.read(settingsUiPortProvider).showAppLogs(context),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.appLogs.toUpperCase(), style: diagnosticsLabelStyle()),
              Icon(Icons.chevron_right, size: 20.sp, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}
