import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The Defyx Assistant's section of Diagnostics & Experiments, the only
/// place to set what the chat may use: the user's account and device
/// details and their chats to improve the assistant. Mirrored
/// in right-to-left languages: the labels on the right, the switches on
/// the left.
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
          child: Text(
            l10n.settingsAssistantSection.toUpperCase(),
            textAlign: TextAlign.start,
            style: diagnosticsLabelStyle().copyWith(
              fontSize: 12.sp,
              color: Colors.black45,
            ),
          ),
        ),
        LabeledSwitch(
          key: const ValueKey('settings-share-details'),
          label: l10n.assistantShareDetails,
          value: preferences.shareDetails,
          onChanged: notifier.setShareDetails,
          style: diagnosticsLabelStyle(),
          followLocale: true,
        ),
        LabeledSwitch(
          key: const ValueKey('settings-help-improve'),
          label: l10n.assistantHelpImprove,
          value: preferences.training,
          onChanged: notifier.setTraining,
          style: diagnosticsLabelStyle(),
          followLocale: true,
        ),
      ],
    );
  }
}
