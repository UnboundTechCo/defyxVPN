import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the Defyx Assistant chat may use: the user's account and device
/// details, and their chats to improve the assistant. Both on until the user
/// turns them off; the chat links here.
class DiagnosticsAssistantRows extends ConsumerWidget {
  const DiagnosticsAssistantRows({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final preferences = ref.watch(assistantPreferencesProvider);
    final notifier = ref.read(assistantPreferencesProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          // Over its rows' labels, which stay at the left in every language.
          child: Text(
            l10n.assistantTitle,
            textAlign: TextAlign.left,
            style: diagnosticsLabelStyle().copyWith(
              fontSize: 12.sp,
              color: Colors.black45,
            ),
          ),
        ),
        DiagnosticsSwitchRow(
          key: const ValueKey('settings-share-details'),
          label: l10n.assistantShareDetails,
          value: preferences.shareDetails,
          onChanged: notifier.setShareDetails,
        ),
        DiagnosticsSwitchRow(
          key: const ValueKey('settings-help-improve'),
          label: l10n.assistantHelpImprove,
          value: preferences.training,
          onChanged: notifier.setTraining,
        ),
      ],
    );
  }
}
