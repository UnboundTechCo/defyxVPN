import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter/foundation.dart';

/// Whether the user sorted the built-in ones of [methods], for settings saved
/// before the app noted it. A method's id ends in the place it had when the
/// app first saw it, so in an order nobody changed these places rise. The
/// oldest ids have no place; there, only the flowline's own order,
/// [byDefault], counts as unsorted.
bool builtInSeemSorted(
  List<SettingsItem> methods,
  List<SettingsItem> byDefault,
) {
  final builtIn = _builtIn(methods);
  return !_placesRise(builtIn) &&
      !listEquals(_titles(builtIn), _titles(_builtIn(byDefault)));
}

List<SettingsItem> _builtIn(List<SettingsItem> items) => [
  for (final item in items)
    if (item.section == MethodSection.builtIn) item,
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
