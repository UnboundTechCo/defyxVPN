import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';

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

  /// Removes every method that came from an imported file.
  Future<void> removeImported();

  Future<FlowlineSettings> getFlowlineSettings();

  /// After signing out, removes the account's methods (premium, market and
  /// rewards) from the saved methods, even when no new flowline can be
  /// fetched. Methods from an imported file stay.
  Future<void> dropAccountMethods();

  /// The saved settings, or null when none have been saved yet (a fresh
  /// install before the first flowline arrives).
  Future<FlowlineSettings?> getSavedFlowlineSettings();
}
