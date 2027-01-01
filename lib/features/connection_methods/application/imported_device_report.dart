import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/premium/application/imported_device_provider.dart';
import 'package:defyx_vpn/features/premium/domain/imported_device_answer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final importedDeviceReportProvider = Provider<ImportedDeviceReport>(
  (ref) => ImportedDeviceReport(
    ref.read(flowlineServiceProvider),
    ref.read(countImportedDeviceProvider),
  ),
);

/// Makes a device that only has a config's file count among its owner's
/// devices, as one that signs in does, and follows the answer.
class ImportedDeviceReport {
  const ImportedDeviceReport(this._flowline, this._count);

  final IFlowlineService _flowline;
  final CountImportedDevice _count;

  /// Call it once connected through [method]. A plan that has no room for
  /// this device goes from the list; the connection in use stays, so nobody
  /// is suddenly unprotected. Null when [method] isn't imported, or without
  /// an answer: then the next connect asks again.
  Future<ImportedDeviceAnswer?> send(String method) async {
    final plan = await _flowline.importedPlan(method);
    if (plan == null) return null;
    final answer = await _count(
      subscriptionId: plan.id,
      link: plan.link,
      countedAs: plan.deviceId,
    );
    switch (answer) {
      case DeviceCounted(:final id?) when id != plan.deviceId:
        await _flowline.countedAs(plan.id, id);
      case DeviceLimitReached() || DeviceRemoved():
        await _flowline.removeImported(planId: plan.id);
      case DeviceCounted() || null:
    }
    return answer;
  }
}
