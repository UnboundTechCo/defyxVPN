import 'package:defyx_vpn/features/connection_methods/application/imported_methods.dart';
import 'package:defyx_vpn/features/connection_methods/domain/imported_plan.dart';

/// Where a method keeps this device's entry among its owner's devices.
const importedDeviceField = 'importedDevice';

/// The plan of the imported method called [name], in any case, or null when
/// it isn't one, or names no plan or address.
ImportedPlan? importedPlanOf(List<dynamic> methods, String name) {
  final imported = importedMethodsOf(methods);
  final inUse = imported
      .where((m) => '${m['label']}'.toUpperCase() == name.toUpperCase())
      .firstOrNull;
  final id = '${inUse?['planId'] ?? ''}';
  if (inUse == null || id.isEmpty) return null;

  final ofPlan = imported.where((method) => _isOf(method, id)).toList();
  // The SOS method has its servers in it and no address of its own.
  final link = [inUse, ...ofPlan].expand(_links).firstOrNull;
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

List<dynamic> withoutImportedPlan(List<dynamic> methods, String id) => [
  for (final method in methods)
    if (!_isOf(method, id)) method,
];

bool _isOf(Object? method, String id) =>
    isImportedMethod(method) && '${(method! as Map)['planId']}' == id;

Iterable<String> _links(Map<String, dynamic> method) => [
  if (method['steps'] case final List<dynamic> steps)
    for (final step in steps)
      if (step is Map && '${step['url']}'.startsWith('http'))
        step['url'] as String,
];
