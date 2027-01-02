import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';
import 'package:defyx_vpn/features/connection_methods/domain/imported_plan.dart';

abstract interface class IFlowlineService {
  Future<String> getFlowline();
  Future<String> getCachedFlowLine();
  Future<String> decodeAndVerifyFlowline(String flowLine);

  /// Loads the methods and saves them: with [offlineMode] the last ones the
  /// core has, else new ones from the server. Methods from imported files
  /// stay.
  Future<void> saveFlowline({
    required bool offlineMode,
    bool forceUpdate = false,
  });

  /// Adds the configs in the text of a `.dfx` file to the methods.
  Future<FlowlineImport> importFile(String content);

  /// Removes the methods that came from an imported file: those of the plan
  /// [planId], or all of them.
  Future<void> removeImported({String? planId});

  /// The imported plans to ask the backend about once connected through
  /// [method]: its own, if it is imported, and those that count this device.
  Future<List<ImportedPlan>> importedPlans(String method);

  /// Keeps this device's entry among the devices of the imported plan's owner,
  /// and puts the plan's [current] methods, if any, in place of the imported
  /// ones.
  Future<void> countedAs(
    String planId,
    int deviceId, {
    List<Map<String, dynamic>> current = const [],
  });

  Future<FlowlineSettings> getFlowlineSettings();

  /// After signing out, removes the account's methods (premium, market and
  /// rewards) from the saved methods, even when no new flowline can be
  /// fetched. Methods from an imported file stay.
  Future<void> dropAccountMethods();

  /// The saved settings, or null when none have been saved yet (a fresh
  /// install before the first flowline arrives).
  Future<FlowlineSettings?> getSavedFlowlineSettings();
}
