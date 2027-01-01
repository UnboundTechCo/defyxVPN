import 'dart:convert';

import 'package:defyx_vpn/features/settings/application/flowline_item_factory.dart';

/// Marks a saved method that came from a file the user imported. No server
/// lists it for this device, so it stays in the list through every update,
/// until it expires, the account lists the same config, or the user removes it.
const importedField = 'imported';

bool isImportedMethod(Object? method) =>
    method is Map<String, dynamic> && method[importedField] == true;

List<Map<String, dynamic>> importedMethodsOf(List<dynamic> methods) => [
  for (final method in methods)
    if (method is Map<String, dynamic> && isImportedMethod(method)) method,
];

List<dynamic> withoutImportedMethods(List<dynamic> methods) => [
  for (final method in methods)
    if (!isImportedMethod(method)) method,
];

/// The [imported] methods, marked, in front of [methods]: without those that
/// have expired by [now] or are in [methods] already, and each with a name of
/// its own, as the core tells methods apart by their name.
List<dynamic> withImportedMethods(
  List<dynamic> methods,
  List<Map<String, dynamic>> imported,
  DateTime now,
) {
  final others = methods.whereType<Map<String, dynamic>>();
  final configs = {for (final method in others) _configOf(method)};
  final names = {for (final method in others) '${method['label']}'};
  return [
    for (final method in imported)
      if (!hasExpired(method, now) && configs.add(_configOf(method)))
        {...method, 'label': _freeName(method, names), importedField: true},
    ...methods,
  ];
}

/// [before] and what a new file brings: a config it brings again is replaced.
List<Map<String, dynamic>> withNewImports(
  List<Map<String, dynamic>> before,
  List<Map<String, dynamic>> added,
) {
  final renewed = {for (final method in added) _configOf(method)};
  return [
    for (final method in before)
      if (!renewed.contains(_configOf(method))) method,
    ...added,
  ];
}

/// Whether [method] has an end date and it has passed by [now].
bool hasExpired(Map<String, dynamic> method, DateTime now) =>
    FlowlineItemFactory.fromFlow(method, sortOrder: 0).isExpiredAt(now);

/// Which config [method] is, whatever its name: a part of a subscription, or
/// without one the addresses it connects to.
String _configOf(Map<String, dynamic> method) {
  final planId = method['planId'];
  if (planId != null && '$planId'.isNotEmpty) {
    return jsonEncode(['$planId', method['country'], method['sos'] == true]);
  }
  final steps = method['steps'];
  final urls = [
    if (steps is List)
      for (final step in steps)
        if (step is Map && step['url'] is String) step['url'],
  ];
  return jsonEncode(urls.isEmpty ? steps : urls);
}

/// The name of [method], changed only where the core couldn't tell it apart:
/// it gets the methods to try as one line with commas, and ignores case. Adds
/// the name to [names].
String _freeName(Map<String, dynamic> method, Set<String> names) {
  final name = '${method['label'] ?? ''}'
      .replaceAll(RegExp(r'[,\s]+'), ' ')
      .trim();
  final taken = {for (final other in names) other.toLowerCase()};
  var free = name;
  for (var n = 2; taken.contains(free.toLowerCase()); n++) {
    free = '$name $n';
  }
  names.add(free);
  return free;
}
