import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/connection_methods/domain/fastest_first.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_group_edits.dart';
import 'package:defyx_vpn/features/settings/application/settings_localizer.dart';
import 'package:defyx_vpn/features/settings/application/settings_state.dart';
import 'package:defyx_vpn/features/settings/application/settings_text.dart';
import 'package:defyx_vpn/features/settings/application/static_settings_groups.dart';
import 'package:defyx_vpn/features/settings/data/settings_store.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The settings groups: loaded from storage, kept in step with the
/// flowline, and saved after every change.
class SettingsNotifier extends Notifier<SettingsState> {
  late final SettingsStore _store;
  bool _isInitialized = false;
  static const _connection = SettingsGroupId.connectionMethod;

  @override
  SettingsState build() {
    _store = SettingsStore(ref.read(secureStorageProvider));
    _initializeSettings();
    return const SettingsState(groups: {});
  }

  Future<void> _initializeSettings() async {
    final groups = await _store.loadGroups();
    if (groups != null) state = state.copyWith(groups: groups);
    await _updateConnectionMethodFromFlowLine(SettingsText());
    _ensureStaticGroups();
    _isInitialized = true;
    AppLog.debug('Settings initialized');
  }

  Future<void> _saveSettings() async {
    if (!_isInitialized && state.groups.isEmpty) return;
    await _store.saveGroups(state.groups);
  }

  void _updateGroup(SettingsGroup group) =>
      state = state.copyWith(groups: {...state.groups, group.id: group});

  void _ensureStaticGroups([SettingsText? text]) {
    final updatedGroups = withStaticGroups(
      state.groups,
      text ?? SettingsText(),
    );
    state = state.copyWith(groups: updatedGroups);
    // Only save if we have connection_method loaded (not empty state)
    if (updatedGroups.containsKey(SettingsGroupId.connectionMethod)) {
      _saveSettings();
    }
  }

  bool _trafficSwitchOn(String itemId) =>
      trafficSwitchOn(state.groups[SettingsGroupId.trafficControl], itemId);

  bool isDeepScanEnabled() => _trafficSwitchOn(SettingsItemId.deepScan);

  bool isKillSwitchEnabled() => _trafficSwitchOn(SettingsItemId.killSwitch);

  SettingsGroup _defaultConnectionGroup(List<dynamic> flow, SettingsText t) =>
      defaultConnectionMethodGroup(flow, t, state.groups[_connection]);

  Future<void> _updateConnectionMethodFromFlowLine(SettingsText text) async {
    try {
      final flowline = await _store.loadFlowline();
      if (flowline.isEmpty) {
        _updateGroup(_defaultConnectionGroup([], text));
        return;
      }

      final saved = await _store.readGroup(SettingsGroupId.connectionMethod);
      _updateGroup(
        saved == null
            ? _defaultConnectionGroup(flowline, text)
            : syncedConnectionMethodGroup(saved, flowline, text),
      );
    } catch (e) {
      AppLog.error('Error updating connection method: $e');
      final flowline = await _store.loadFlowline();
      _updateGroup(_defaultConnectionGroup(flowline, text));
    }
  }

  void toggleSetting(String groupId, String itemId, [BuildContext? context]) =>
      _edit(groupId, (group) {
        final toggled = withItemToggled(group, itemId, DateTime.now());
        return _ifAMethodStaysOn(toggled, context);
      });

  /// Switches a plan with several methods on or off. While it's off, none of
  /// its methods are tried; back on, they follow their own switches again.
  void togglePlan(String groupId, String planId, [BuildContext? context]) =>
      _edit(groupId, (group) {
        final toggled = withPlanToggled(group, planId, DateTime.now());
        return _ifAMethodStaysOn(toggled, context);
      });

  /// [group], unless it is the connection methods and none would be left for
  /// DXcore to try; then it says so and changes nothing.
  SettingsGroup? _ifAMethodStaysOn(
    SettingsGroup? group,
    BuildContext? context,
  ) {
    if (group == null || keepsAMethodOn(group)) return group;
    if (context != null) {
      ToastUtil.showToast(SettingsText(context).atLeastOneCoreRequired);
    }
    return null;
  }

  /// Saves what [edit] makes of the group [groupId]; null changes nothing.
  void _edit(String groupId, SettingsGroup? Function(SettingsGroup) edit) {
    final group = state.groups[groupId];
    final edited = group == null ? null : edit(group);
    if (edited == null) return;
    _updateGroup(edited);
    _saveSettings();
  }

  /// Moves one block (a method, or a plan with its locations) within its
  /// section, or one location within its plan, so it ends up at [newIndex].
  /// [blocks] lists the item ids of every block in that list, in order.
  void reorderBlocks(
    String groupId,
    List<List<String>> blocks,
    int oldIndex,
    int newIndex,
  ) => _edit(
    groupId,
    (group) => group.isDraggable
        ? withBlockMoved(group, blocks, oldIndex, newIndex)
        : null,
  );

  /// Remembers that the user opened or closed a section or plan.
  void setExpanded(String groupId, String key, bool expanded) => _edit(
    groupId,
    (group) => group.copyWith(expanded: {...group.expanded, key: expanded}),
  );

  /// Keeps which methods connect best, the best first, by their titles.
  void noteBestMethods(List<String> titles) =>
      _edit(_connection, (group) => group.copyWith(bestMethods: titles));

  /// Keeps that [title] just failed to connect, if it is a plan's country.
  void noteFailed(String title) =>
      _edit(_connection, (group) => FastestFirst.withFailure(group, title));

  /// Puts the lists the user never sorted in the app's order (AppsOrder).
  void sortLists() =>
      _edit(_connection, (group) => withAppsOrder(group, DateTime.now()));

  String getConnectionMethodPattern() {
    final group = state.groups[_connection];
    if (group == null) return '';
    return activeConnectionMethods(group).map((item) => item.title).join(',');
  }

  bool isPremiumCustomer() =>
      state.groups[_connection]?.items.any((item) => item.isPremium) ?? false;

  String getPattern() => getConnectionMethodPattern();

  Future<void> resetToDefault({BuildContext? context}) async {
    final text = SettingsText(context);
    final flowline = await _store.loadFlowline();
    _updateGroup(_defaultConnectionGroup(flowline, text));
    _saveSettings();
  }

  Future<void> resetGroupToDefault(
    String groupId, {
    BuildContext? context,
  }) async {
    if (groupId == SettingsGroupId.connectionMethod) {
      await resetToDefault(context: context);
    }
  }

  Future<void> saveState() async => await _saveSettings();

  void applyLocalization(BuildContext context) {
    state = state.copyWith(
      groups: localizedSettingsGroups(state.groups, SettingsText(context)),
    );
  }

  Future<void> updateSettingsBasedOnFlowLine({BuildContext? context}) async {
    final text = SettingsText(context);
    await _updateConnectionMethodFromFlowLine(text);
    _ensureStaticGroups(text);
  }
}
