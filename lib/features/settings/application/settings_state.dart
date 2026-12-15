import 'package:defyx_vpn/features/settings/domain/settings_group.dart';

class SettingsState {
  final Map<String, SettingsGroup> groups;
  final bool isLoading;

  const SettingsState({required this.groups, this.isLoading = false});

  SettingsState copyWith({
    Map<String, SettingsGroup>? groups,
    bool? isLoading,
  }) {
    return SettingsState(
      groups: groups ?? this.groups,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  List<SettingsGroup> get groupList =>
      groups.values.where((group) => group.items.isNotEmpty).toList();

  SettingsGroup? getGroup(String id) => groups[id];
}
