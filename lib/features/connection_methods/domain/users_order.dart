import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter/foundation.dart';

/// Whether the list of [group] that [row] is in is the user's own: they
/// sorted it. Until settings an older version saved are synced, nobody
/// knows, so it counts as theirs.
bool isUsersList(SettingsGroup group, SettingsItem row) =>
    row.section == MethodSection.builtIn
    ? group.builtInSorted ?? true
    : group.sortedPlans?.contains(row.planId) ?? true;

// Which lists the user sorted, for settings saved before the app noted it. A
// method's id ends in the place it had when the app first saw it, so in an
// order nobody changed these places rise. The oldest ids have no place;
// there, only the flowline's own order, `byDefault`, counts as unsorted.

/// Whether the user sorted the built-in ones of [methods].
bool builtInSeemSorted(
  List<SettingsItem> methods,
  List<SettingsItem> byDefault,
) => _seemSorted(_builtIn(methods), _builtIn(byDefault));

/// The plans whose countries among [methods] the user sorted, or switched
/// on or off.
List<String> plansThatSeemSorted(
  List<SettingsItem> methods,
  List<SettingsItem> byDefault,
) {
  final onByDefault = {
    for (final item in byDefault)
      if (item.isEnabled) item.title,
  };
  bool isUsers(String planId) {
    final rows = _ofPlan(methods, planId);
    return _seemSorted(rows, _ofPlan(byDefault, planId)) ||
        rows.any((row) => row.isEnabled != onByDefault.contains(row.title));
  }

  return MethodLayout.multiLocationPlans(methods).where(isUsers).toList();
}

bool _seemSorted(List<SettingsItem> rows, List<SettingsItem> byDefault) =>
    !_placesRise(rows) && !listEquals(_titles(rows), _titles(byDefault));

List<SettingsItem> _builtIn(List<SettingsItem> items) => [
  for (final item in items)
    if (item.section == MethodSection.builtIn) item,
];

List<SettingsItem> _ofPlan(List<SettingsItem> items, String planId) => [
  for (final item in items)
    if (item.planId == planId) item,
];

List<String> _titles(List<SettingsItem> items) => [
  for (final item in items) item.title,
];

bool _placesRise(List<SettingsItem> items) {
  var last = -1;
  for (final item in items) {
    final place = item.id.startsWith(item.title)
        ? int.tryParse(item.id.substring(item.title.length))
        : null;
    if (place == null || place <= last) return false;
    last = place;
  }
  return true;
}
