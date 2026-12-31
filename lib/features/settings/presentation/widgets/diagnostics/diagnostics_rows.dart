import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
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

/// The style of the note under a label.
TextStyle diagnosticsNoteStyle() => TextStyle(
  fontSize: 12.sp,
  fontFamily: AppTheme.fontFamily,
  color: Colors.grey[600],
  height: 17 / 12,
);

/// The space between two switch rows, the same in every section.
class DiagnosticsRowGap extends StatelessWidget {
  const DiagnosticsRowGap({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(height: 12.h);
}

/// A labelled switch, mirrored in right-to-left languages like the rest of
/// the dialog: the label on the right, the switch on the left. A [note] under
/// the label says what the label can't.
class DiagnosticsSwitchRow extends StatelessWidget {
  const DiagnosticsSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.note,
  });

  final String label;
  final String? note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => LabeledSwitch(
    label: label,
    value: value,
    onChanged: onChanged,
    style: diagnosticsLabelStyle(),
    note: note,
    noteStyle: diagnosticsNoteStyle(),
    followLocale: true,
  );
}

/// Opens the app logs.
class DiagnosticsAppLogsRow extends ConsumerWidget {
  const DiagnosticsAppLogsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DiagnosticsLinkRow(
    label: AppLocalizations.of(context).appLogs,
    onTap: () => ref.read(settingsUiPortProvider).showAppLogs(context),
  );
}

/// Opens the crashes kept on the device.
class DiagnosticsCrashLogsRow extends ConsumerWidget {
  const DiagnosticsCrashLogsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => DiagnosticsLinkRow(
    label: AppLocalizations.of(context).crashLogs,
    onTap: () => ref.read(settingsUiPortProvider).showCrashLogs(context),
  );
}

/// A row that opens something, its label in capitals and a chevron.
class DiagnosticsLinkRow extends StatelessWidget {
  const DiagnosticsLinkRow({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TvFocusRing(
      borderRadius: BorderRadius.circular(6.r),
      ringOutset: 4,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 6.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label.toUpperCase(), style: diagnosticsLabelStyle()),
                Icon(Icons.chevron_right, size: 20.sp, color: Colors.grey[400]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
