import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/features/settings/application/quality_checks_setting.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/panel_switch_row.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/settings_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Settings › Health checks: whether the core checks the connection by
/// itself, and whether the app asks how good it is.
class HealthChecksPanel extends ConsumerWidget {
  const HealthChecksPanel({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (context) => const HealthChecksPanel(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SettingsPanel(
      title: l10n.settingsHealthChecks,
      rows: [
        PanelSwitchRow(
          label: l10n.settingsQualityChecks,
          note: l10n.settingsQualityChecksNote,
          value: ref.watch(qualityChecksSettingProvider),
          onChanged: ref.read(qualityChecksSettingProvider.notifier).setEnabled,
          autofocus: TvSupport.isTv,
        ),
        const PanelRowGap(),
        PanelSwitchRow(
          label: l10n.settingsConfigFeedback,
          note: l10n.settingsConfigFeedbackNote,
          value: ref.watch(configFeedbackSettingProvider),
          onChanged: ref
              .read(configFeedbackSettingProvider.notifier)
              .setEnabled,
        ),
      ],
    );
  }
}
