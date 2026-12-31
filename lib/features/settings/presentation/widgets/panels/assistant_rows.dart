import 'package:defyx_vpn/features/settings/presentation/widgets/panels/panel_switch_row.dart';
import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The Defyx Assistant's part of the privacy panel, the only place to set
/// what the chat may use: the user's account and device details, and their
/// chats to improve the assistant.
class AssistantRows extends ConsumerWidget {
  const AssistantRows({super.key, this.autofocus = false});

  /// Whether the first switch has the focus once the panel is open.
  final bool autofocus;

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
          child: Semantics(
            header: true,
            child: Text(
              l10n.settingsAssistantSection.toUpperCase(),
              textAlign: TextAlign.start,
              style: PanelSwitchRow.labelStyle.copyWith(
                fontSize: 12.sp,
                color: Colors.black54,
              ),
            ),
          ),
        ),
        PanelSwitchRow(
          key: const ValueKey('settings-share-details'),
          label: l10n.assistantShareDetails,
          note: l10n.assistantShareDetailsNote,
          value: preferences.shareDetails,
          onChanged: notifier.setShareDetails,
          autofocus: autofocus,
        ),
        const PanelRowGap(),
        PanelSwitchRow(
          key: const ValueKey('settings-help-improve'),
          label: l10n.assistantHelpImprove,
          note: l10n.assistantHelpImproveNote,
          value: preferences.training,
          onChanged: notifier.setTraining,
        ),
      ],
    );
  }
}
