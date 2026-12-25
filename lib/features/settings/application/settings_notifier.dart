import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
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

  void _updateGroup(SettingsGroup group) {
    final updatedGroups = Map<String, SettingsGroup>.from(state.groups);
    updatedGroups[group.id] = group;
    state = state.copyWith(groups: updatedGroups);
  }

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

  void toggleSetting(String groupId, String itemId, [BuildContext? context]) {
    final group = state.groups[groupId];
    if (group == null) return;
    final updated = withItemToggled(group, itemId, DateTime.now());
    if (updated != null) _commitIfAMethodStaysOn(updated, context);
  }

  /// Switches a plan with several methods on or off. While it's off, none of
  /// its methods are tried; back on, they follow their own switches again.
  void togglePlan(String groupId, String planId, [BuildContext? context]) {
    final group = state.groups[groupId];
    if (group == null) return;
    final updated = withPlanToggled(group, planId, DateTime.now());
    if (updated != null) _commitIfAMethodStaysOn(updated, context);
  }

  /// Saves [group], unless it is the connection methods and none would be
  /// left for DXcore to try; then it says so instead.
  void _commitIfAMethodStaysOn(SettingsGroup group, BuildContext? context) {
    if (!keepsAMethodOn(group)) {
      if (context != null) {
        ToastUtil.showToast(SettingsText(context).atLeastOneCoreRequired);
      }
      return;
    }
    _commit(group);
  }

  void _commit(SettingsGroup group) {
    _updateGroup(group);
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
  ) {
    final group = state.groups[groupId];
    if (group == null || !group.isDraggable) return;
    final updated = withBlockMoved(group, blocks, oldIndex, newIndex);
    if (updated != null) _commit(updated);
  }

  /// Remembers that the user opened or closed a section or plan.
  void setExpanded(String groupId, String key, bool expanded) {
    final group = state.groups[groupId];
    if (group == null) return;

    _commit(group.copyWith(expanded: {...group.expanded, key: expanded}));
  }

  String getConnectionMethodPattern() {
    final group = state.groups[SettingsGroupId.connectionMethod];
    if (group == null) return '';
    return activeConnectionMethods(group).map((item) => item.title).join(',');
  }

  bool isPremiumCustomer() {
    final group = state.groups[SettingsGroupId.connectionMethod];
    if (group == null) return false;
    return group.items.any((item) => item.isPremium);
  }

  String getPattern() => getConnectionMethodPattern();

  /// True until the user sorts the built-in methods.
  bool hasDefaultMethodOrder() =>
      state.groups[_connection]?.builtInSorted == false;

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

  Future<void> refreshFromFlowLine({BuildContext? context}) =>
      updateSettingsBasedOnFlowLine(context: context);
}
