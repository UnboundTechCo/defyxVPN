import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/settings/application/settings_ui_port.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/app_group/language_row.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/health_checks_panel.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/panels/privacy_panel.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_group_frame.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_item_widget.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The group "App" at the end of the settings page: the language, haptic
/// feedback and the ways to the panels. Each of these keeps its choice in a
/// store of its own, so the group isn't one of settingsProvider's.
class AppSettingsGroup extends ConsumerWidget {
  const AppSettingsGroup({super.key});

  /// Only phones and tablets vibrate.
  static bool get _hasHaptics =>
      !kIsWeb &&
      !TvSupport.isTv &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SettingsGroupFrame(
      title: l10n.settingsAppGroup,
      child: Column(
        children: [
          const LanguageRow(),
          if (_hasHaptics)
            _row(
              id: 'haptics',
              title: l10n.settingsHapticFeedback,
              switchedOn: ref.watch(hapticsProvider),
              onTap: () => ref
                  .read(hapticsProvider.notifier)
                  .setEnabled(!ref.read(hapticsProvider)),
            ),
          _row(
            id: 'health_checks',
            title: l10n.settingsHealthChecks,
            onTap: () => HealthChecksPanel.show(context),
          ),
          if (PrivacyPanel.hasRows)
            _row(
              id: 'privacy',
              title: l10n.settingsPrivacy,
              onTap: () => PrivacyPanel.show(context),
            ),
          _row(
            id: 'logs',
            title: l10n.appLogs,
            onTap: () => ref.read(settingsUiPortProvider).showAppLogs(context),
            isLast: true,
          ),
        ],
      ),
    );
  }

  /// A row that opens something, or with [switchedOn] one with a switch.
  Widget _row({
    required String id,
    required String title,
    required VoidCallback onTap,
    bool? switchedOn,
    bool isLast = false,
  }) => SettingsItemWidget(
    key: ValueKey('app-settings-$id'),
    item: SettingsItem(
      id: id,
      title: title,
      isEnabled: switchedOn ?? true,
      isAccessible: true,
      itemType: switchedOn == null
          ? SettingsItemType.navigation
          : SettingsItemType.toggle,
    ),
    onToggle: onTap,
    showSeparator: true,
    isLastItem: isLast,
  );
}
