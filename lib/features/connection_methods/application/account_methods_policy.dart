import 'dart:convert';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/features/connection_methods/application/account_methods_filter.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the methods of an account out of the saved methods while nobody is
/// signed in.
class AccountMethodsPolicy {
  AccountMethodsPolicy(this._secureStorage, this._container);

  final ISecureStorage _secureStorage;
  final ProviderContainer _container;

  /// Whether account methods must be kept out of the saved methods: nobody is
  /// signed in, and the methods don't come from an imported file (which works
  /// signed out, so its premium methods stay).
  Future<bool> keepsOut(SharedPreferences prefs) async {
    final token = await _container.read(authProvider.notifier).getToken();
    if (token.isNotEmpty) return false;

    final imported =
        prefs.getString(FlowLineNotifier.modeKey) ==
            FlowLineNotifier.importedMode ||
        _container.read(flowLineProvider).mode == FlowLineNotifier.importedMode;
    return !imported;
  }

  /// Removes the account methods from the saved methods, when [keepsOut].
  Future<void> drop() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await keepsOut(prefs)) return;

      final saved = await _secureStorage.read(flowLineKey);
      if (saved == null || saved.isEmpty) return;

      final methods = json.decode(saved);
      if (methods is! List) return;

      final kept = withoutAccountMethods(methods);
      if (kept.length == methods.length) return;

      await _secureStorage.write(flowLineKey, json.encode(kept));
      await _container
          .read(settingsProvider.notifier)
          .updateSettingsBasedOnFlowLine();
    } catch (e, stack) {
      AppLog.error('Failed to drop account methods: $e');
      await DesktopErrorLogger().logError(
        'FlowlineService.dropAccountMethods',
        e,
        stack,
      );
    }
  }
}
