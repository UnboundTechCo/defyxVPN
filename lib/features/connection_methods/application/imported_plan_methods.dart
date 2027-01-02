import 'package:defyx_vpn/features/connection_methods/application/imported_methods.dart';
import 'package:defyx_vpn/features/connection_methods/domain/imported_plan.dart';

/// Where a method keeps this device's entry among its owner's devices.
const importedDeviceField = 'importedDevice';

/// The imported plans to ask about once connected through the method called
/// [name], in any case: its own, and those that this device counts for
/// already. A plan whose servers are gone can't be the one in use.
List<ImportedPlan> plansToAskAbout(List<dynamic> methods, String name) {
  final imported = importedMethodsOf(methods);
  final inUse = imported
      .where((m) => '${m['label']}'.toUpperCase() == name.toUpperCase())
      .firstOrNull;
  final ids = {
    if (inUse != null) _planIdOf(inUse),
    for (final method in imported)
      if (method[importedDeviceField] is int) _planIdOf(method),
  };
  return [
    for (final id in ids)
      if (id.isNotEmpty) ?_planOf(imported, id, inUse),
  ];
}

/// Plan [id], or null when it has no address. That of [inUse] comes first.
ImportedPlan? _planOf(
  List<Map<String, dynamic>> imported,
  String id,
  Map<String, dynamic>? inUse,
) {
  final ofPlan = imported.where((method) => _isOf(method, id)).toList();
  // The SOS method has its servers in it and no address of its own.
  final link = [
    if (_isOf(inUse, id)) inUse!,
    ...ofPlan,
  ].expand(_links).firstOrNull;
  if (link == null) return null;
  return ImportedPlan(
    id: id,
    link: link,
    deviceId: ofPlan
        .map((method) => method[importedDeviceField])
        .whereType<int>()
        .firstOrNull,
  );
}

/// [methods], where the imported ones of plan [id] know this device as
/// [deviceId].
List<dynamic> withImportedDevice(
  List<dynamic> methods,
  String id,
  int deviceId,
) => [
  for (final method in methods)
    if (_isOf(method, id))
      {...method as Map<String, dynamic>, importedDeviceField: deviceId}
    else
      method,
];

/// [methods] with [current], what the plan [id] has now, in place of its
/// imported ones, for this device's entry [deviceId]. The same [methods] when
/// there are none to replace, as after the user removed them, or none to put.
List<dynamic> withCurrentPlan(
  List<dynamic> methods,
  String id,
  List<Map<String, dynamic>> current,
  int deviceId,
) {
  final place = methods.indexWhere((method) => _isOf(method, id));
  final own = current.where((method) => _planIdOf(method) == id);
  if (place < 0 || own.isEmpty) return methods;

  final others = withoutImportedPlan(methods, id);
  final names = {
    for (final method in others.whereType<Map<String, dynamic>>())
      '${method['label']}',
  };
  return [
    ...others.take(place),
    for (final method in own)
      {
        ...method,
        'label': freeName(method, names),
        importedField: true,
        importedDeviceField: deviceId,
      },
    ...others.skip(place),
  ];
}

List<dynamic> withoutImportedPlan(List<dynamic> methods, String id) => [
  for (final method in methods)
    if (!_isOf(method, id)) method,
];

bool _isOf(Object? method, String id) =>
    isImportedMethod(method) &&
    _planIdOf(method! as Map<String, dynamic>) == id;

String _planIdOf(Map<String, dynamic> method) => '${method['planId'] ?? ''}';

Iterable<String> _links(Map<String, dynamic> method) => [
  if (method['steps'] case final List<dynamic> steps)
    for (final step in steps)
      if (step is Map && '${step['url']}'.startsWith('http'))
        step['url'] as String,
];
