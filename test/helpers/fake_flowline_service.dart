import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';

/// Records what the VPN asks of the flowline service; never reaches a server.
class FakeFlowlineService implements IFlowlineService {
  final saves = <({bool offlineMode, bool forceUpdate})>[];
  int droppedAccountMethods = 0;
  bool failSaves = false;

  @override
  Future<void> saveFlowline({
    required bool offlineMode,
    String? flowLine,
    bool forceUpdate = false,
  }) async {
    saves.add((offlineMode: offlineMode, forceUpdate: forceUpdate));
    if (failSaves) throw StateError('save failed');
  }

  @override
  Future<void> dropAccountMethods() async => droppedAccountMethods++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<FlowlineSettings?> getSavedFlowlineSettings() async => null;
}
