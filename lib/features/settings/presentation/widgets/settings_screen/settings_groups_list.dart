import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group_widget.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The settings groups, wired to the settings notifier.
class SettingsGroupsList extends ConsumerWidget {
  const SettingsGroupsList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);
    final splitTunnelMode = ref.watch(
      splitTunnelProvider.select((config) => config.mode),
    );
    final groups = settingsState.groupList
        .map(
          (group) => _withSplitTunnelSubtitle(context, group, splitTunnelMode),
        )
        .map(_withoutAutoReconnect)
        .toList();
    return Column(
      children: groups
          .map(
            (group) => SettingsGroupWidget(
              key: ValueKey(group.id),
              group: group,
              showSeparators: true,
              onToggle: (groupId, itemId) {
                settingsNotifier.toggleSetting(groupId, itemId, context);
              },
              onReorderBlocks: group.isDraggable
                  ? (blocks, oldIndex, newIndex) {
                      settingsNotifier.reorderBlocks(
                        group.id,
                        blocks,
                        oldIndex,
                        newIndex,
                      );
                    }
                  : null,
              onTogglePlan: (planId) {
                settingsNotifier.togglePlan(group.id, planId, context);
              },
              onExpandedChange: (key, expanded) {
                settingsNotifier.setExpanded(group.id, key, expanded);
              },
              onReset: group.id == SettingsGroupId.connectionMethod
                  ? () {
                      settingsNotifier.resetGroupToDefault(
                        group.id,
                        context: context,
                      );
                    }
                  : null,
              onNavigate: (route) => context.push(route),
            ),
          )
          .toList(),
    );
  }

  SettingsGroup _withSplitTunnelSubtitle(
    BuildContext context,
    SettingsGroup group,
    SplitTunnelMode mode,
  ) {
    if (group.id != SettingsGroupId.trafficControl) return group;

    final l10n = AppLocalizations.of(context);
    final subtitle = switch (mode) {
      SplitTunnelMode.off => l10n.splitTunnelModeOff,
      SplitTunnelMode.excludeSelected => l10n.settingsExcluded,
      SplitTunnelMode.onlySelected => l10n.settingsIncluded,
    };
    return group.copyWith(
      items: [
        for (final item in group.items)
          item.id == SettingsItemId.splitTunnel
              ? item.copyWith(subtitle: subtitle)
              : item,
      ],
    );
  }

  // Auto Reconnect is saved with this group but toggled from the
  // Diagnostics & Experiments dialog.
  static SettingsGroup _withoutAutoReconnect(SettingsGroup group) {
    if (group.id != SettingsGroupId.trafficControl) return group;
    return group.copyWith(
      items: [
        for (final item in group.items)
          if (item.id != SettingsItemId.healthCheck) item,
      ],
    );
  }
}
