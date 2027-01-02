import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';
import 'package:defyx_vpn/features/connection_methods/domain/imported_plan.dart';

/// Records what the VPN asks of the flowline service; never reaches a server.
class FakeFlowlineService implements IFlowlineService {
  final saves = <({bool offlineMode, bool forceUpdate})>[];
  int droppedAccountMethods = 0;
  bool failSaves = false;
  FlowlineImport importOutcome = FlowlineImport.configs;
  final imported = <String>[];
  int removedImports = 0;

  @override
  Future<void> saveFlowline({
    required bool offlineMode,
    bool forceUpdate = false,
  }) async {
    saves.add((offlineMode: offlineMode, forceUpdate: forceUpdate));
    if (failSaves) throw StateError('save failed');
  }

  @override
  Future<void> dropAccountMethods() async => droppedAccountMethods++;

  @override
  Future<FlowlineImport> importFile(String content) async {
    imported.add(content);
    return importOutcome;
  }

  @override
  Future<void> removeImported({String? planId}) async => removedImports++;

  @override
  Future<List<ImportedPlan>> importedPlans(String method) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<FlowlineSettings?> getSavedFlowlineSettings() async => null;
}
