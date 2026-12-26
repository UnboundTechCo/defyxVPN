import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';

/// Keeps a repackaged copy of the app from connecting once the flowline
/// names the key it is signed with (in its `forceUpdate` map, see
/// FlowlineSaver): for a copy that proves harmful. Its user is told where
/// the original is. Every other copy connects and gets CopyWarning.
///
/// Only asked when AppIntegrity says it is a copy, so naming one of our own
/// keys by mistake stops nobody.
class CopyBlock {
  CopyBlock(this._storage, this._ui);

  final ISecureStorage _storage;
  final VpnUiPort _ui;

  /// True when this copy may not connect; its user has been told.
  Future<bool> stopsConnect() async {
    final saved = await _storage.readMap(apiVersionParametersKey);
    if (saved[copyBlockedField] != true) return false;
    AppLog.warning('Not connecting: the key of this copy is blocked');
    final context = rootNavigatorKey.currentContext;
    if (context != null && context.mounted) {
      await _ui.showUnofficialCopy(context, blocked: true);
    }
    return true;
  }
}
