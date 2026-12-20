import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the Defyx Assistant chat may use: the user's account and device
/// details, and their chats to improve the assistant. Both on until the
/// user turns them off. Shown in the chat's "More details" and in Settings;
/// mirrored in right-to-left languages. Keys: '[keyPrefix]-share-details'
/// and '[keyPrefix]-help-improve'.
class AssistantPreferenceSwitches extends ConsumerWidget {
  const AssistantPreferenceSwitches({
    super.key,
    required this.style,
    required this.keyPrefix,
  });

  final TextStyle style;
  final String keyPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final preferences = ref.watch(assistantPreferencesProvider);
    final notifier = ref.read(assistantPreferencesProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabeledSwitch(
          key: ValueKey('$keyPrefix-share-details'),
          label: l10n.assistantShareDetails,
          value: preferences.shareDetails,
          onChanged: notifier.setShareDetails,
          style: style,
          followLocale: true,
        ),
        LabeledSwitch(
          key: ValueKey('$keyPrefix-help-improve'),
          label: l10n.assistantHelpImprove,
          value: preferences.training,
          onChanged: notifier.setTraining,
          style: style,
          followLocale: true,
        ),
      ],
    );
  }
}
