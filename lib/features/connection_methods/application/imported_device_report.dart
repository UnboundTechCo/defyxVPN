import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/connection_methods/domain/imported_plan.dart';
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
  /// is suddenly unprotected. Any other gets the methods it has now, as the
  /// file is from before a renewal or a change of servers. Gives the answers;
  /// a plan without one is asked about again at the next connect.
  Future<List<ImportedDeviceAnswer>> send(String method) async {
    final plans = await _flowline.importedPlans(method);
    // All at once, while the tunnel is up.
    final answers = await Future.wait(plans.map(_ask));
    return [...answers.nonNulls];
  }

  Future<ImportedDeviceAnswer?> _ask(ImportedPlan plan) async {
    final answer = await _count(
      subscriptionId: plan.id,
      link: plan.link,
      countedAs: plan.deviceId,
    );
    switch (answer) {
      case DeviceCounted(:final id?, :final methods):
        await _flowline.countedAs(plan.id, id, current: methods);
      case DeviceLimitReached() || DeviceRemoved():
        await _flowline.removeImported(planId: plan.id);
      case DeviceCounted() || null:
    }
    return answer;
  }
}
