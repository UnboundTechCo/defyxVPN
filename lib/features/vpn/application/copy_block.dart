import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';

/// Keeps repackaged copies of the app from connecting, and tells their users
/// where the original is. Only asked when AppIntegrity says it is a copy.
///
/// The flowline can lift it (`"unofficial": false` in its `forceUpdate` map,
/// see FlowlineSaver), so a key missing from the official ones can't keep
/// our own users out until the next release.
class CopyBlock {
  CopyBlock(this._storage, this._ui);

  final ISecureStorage _storage;
  final VpnUiPort _ui;

  /// True when this copy may not connect; its user has been told.
  Future<bool> stopsConnect() async {
    if (await _isLifted()) return false;
    AppLog.warning('Not connecting: this app is not signed by us');
    final context = rootNavigatorKey.currentContext;
    if (context != null && context.mounted) {
      await _ui.showUnofficialCopy(context);
    }
    return true;
  }

  Future<bool> _isLifted() async {
    final saved = await _storage.readMap(apiVersionParametersKey);
    return saved[copiesAllowedField] == true;
  }
}
