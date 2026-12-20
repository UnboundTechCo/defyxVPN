import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/assistant_preference_switches.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The Defyx Assistant's section of Diagnostics & Experiments: its title
/// and what the chat may use. Mirrored in right-to-left languages: the
/// labels on the right, the switches on the left.
class DiagnosticsAssistantRows extends StatelessWidget {
  const DiagnosticsAssistantRows({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          child: Text(
            l10n.assistantTitle,
            textAlign: TextAlign.start,
            style: diagnosticsLabelStyle().copyWith(
              fontSize: 12.sp,
              color: Colors.black45,
            ),
          ),
        ),
        AssistantPreferenceSwitches(
          style: diagnosticsLabelStyle(),
          keyPrefix: 'settings',
        ),
      ],
    );
  }
}
