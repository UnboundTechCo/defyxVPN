import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics_experiments_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Opens the Diagnostics & Experiments dialog.
class DiagnosticsExperimentsRow extends StatelessWidget {
  const DiagnosticsExperimentsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TvFocusable(
      onTap: () => DiagnosticsExperimentsDialog.show(context),
      borderRadius: BorderRadius.circular(6.r),
      ringOutset: 4,
      child: Row(
        children: [
          Icon(Icons.science_outlined, size: 16.sp, color: Colors.grey[400]),
          SizedBox(width: 8.w),
          Text(
            l10n.settingsDiagnosticsExperiments.toUpperCase(),
            style: TextStyle(
              fontSize: 13.sp,
              fontFamily: AppTheme.fontFamily,
              fontWeight: FontWeight.w400,
              color: Colors.grey[400],
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
