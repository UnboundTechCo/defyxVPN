import 'package:defyx_vpn/features/connection_methods/domain/reported_methods.dart';
import 'package:defyx_vpn/features/settings/application/connection_method_group.dart';
import 'package:defyx_vpn/features/settings/application/settings_state.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';

/// The connection methods in the settings, named as usage statistics and
/// crash reports may carry them.
extension ReportedMethodsOf on SettingsState {
  /// The methods DXcore is to try.
  String get reportedMethods {
    final group = groups[SettingsGroupId.connectionMethod];
    return ReportedMethods([
      if (group != null) ...activeConnectionMethods(group),
    ]).all;
  }

  /// The method DXcore calls [label], such as the connected one.
  String reportedMethod(String label) {
    final items = groups[SettingsGroupId.connectionMethod]?.items ?? const [];
    return ReportedMethods(splitNavigation(items).methods).named(label);
  }
}
