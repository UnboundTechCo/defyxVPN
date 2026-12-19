import 'dart:convert';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';
import 'package:defyx_vpn/features/connection_methods/application/account_methods_filter.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_saver.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_reader.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/connection_methods/application/flow_line_provider.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop_error_logger.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Goes up by one each time new flowline settings are saved, so whatever is
/// derived from them (such as whether AdMob is on) can be worked out again.
final flowlineSettingsRevisionProvider = StateProvider<int>((ref) => 0);

final flowlineServiceProvider = Provider<IFlowlineService>((ref) {
  final secureStorage = ref.watch(secureStorageProvider);
  return FlowlineService(secureStorage, ref.container);
});

class FlowlineService implements IFlowlineService {
  final ISecureStorage _secureStorage;
  final ProviderContainer _container;
  final _vpnBridge = VpnPorts.flowline;
  final lastFlowlineUpdateKey = 'lastFlowlineUpdate';
  static final _updateFlowlinePerios =
      int.parse(dotenv.env['UPDATE_FLOWLINE_PERIOD'] ?? "60") * 1000;

  late final _saver = FlowlineSaver(
    _secureStorage,
    onSettingsSaved: () {
      // The premium API's base URL can come from the flowline settings.
      _container.invalidate(premiumApiServiceProvider);
      _container.read(flowlineSettingsRevisionProvider.notifier).state++;
    },
  );

  FlowlineService(this._secureStorage, this._container);

  @override
  Future<String> getFlowline() async {
    final token = await _container.read(authProvider.notifier).getToken();
    final flowLine = await _vpnBridge.getFlowLine(token);
    return flowLine;
  }

  @override
  Future<String> getCachedFlowLine() => _vpnBridge.getCachedFlowLine();

  /// Whether account methods must be kept out of the saved methods: nobody is
  /// signed in, and the methods don't come from an imported file (which works
  /// signed out, so its premium methods stay).
  Future<bool> _keepsOutAccountMethods(SharedPreferences prefs) async {
    final token = await _container.read(authProvider.notifier).getToken();
    if (token.isNotEmpty) return false;

    final imported =
        prefs.getString(FlowLineNotifier.modeKey) ==
            FlowLineNotifier.importedMode ||
        _container.read(flowLineProvider).mode == FlowLineNotifier.importedMode;
    return !imported;
  }

  @override
  Future<void> dropAccountMethods() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await _keepsOutAccountMethods(prefs)) return;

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

  @override
  Future<String> decodeAndVerifyFlowline(String flowLine) =>
      _vpnBridge.decodeAndVerifyFlowline(flowLine);

  @override
  Future<void> saveFlowline({
    required bool offlineMode,
    String? flowLine,
    bool forceUpdate = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final isImport = offlineMode && (flowLine?.isNotEmpty ?? false);
    final lastFlowlineUpdate = prefs.getInt(lastFlowlineUpdateKey) ?? 0;
    final shouldUpdate =
        (DateTime.now().millisecondsSinceEpoch - lastFlowlineUpdate) >
        _updateFlowlinePerios;
    if (!shouldUpdate && !offlineMode && !forceUpdate) {
      return;
    }
    final flowlineMode = _container.read(flowLineProvider).mode;

    if (offlineMode) {
      if (flowLine == null || flowLine.isEmpty) {
        flowLine = await getCachedFlowLine();
      } else {
        // Pass to core for decoding and verification
        final verifiedFlowLine = await decodeAndVerifyFlowline(flowLine);
        if (verifiedFlowLine.isEmpty) {
          AppLog.error('Flowline verification failed in core');
          return;
        }
        _container.read(flowLineProvider.notifier).setMode("offline");
        flowLine = verifiedFlowLine;
      }
    } else {
      if (flowlineMode == "offline") {
        flowLine = "";
      } else {
        flowLine = await getFlowline();
      }
    }

    if (flowLine.isNotEmpty) {
      try {
        final decoded = json.decode(flowLine);

        // A structurally-empty/placeholder blob (e.g. "{}") must never overwrite
        // previously-saved good data (would corrupt flowLineKey with "null").
        if (decoded is! Map || decoded['flowLine'] == null) {
          AppLog.warning(
            'Flowline payload has no flowLine data, skipping save',
          );
          return;
        }

        await _saver.savePayload(decoded);

        // The cached flowline is the last one fetched, which can still hold
        // the methods of an account that signed out while offline.
        var methods = decoded['flowLine'];
        if (!isImport &&
            methods is List &&
            await _keepsOutAccountMethods(prefs)) {
          methods = withoutAccountMethods(methods);
        }

        await _saver.saveMethods(methods);
        final settings = _container.read(settingsProvider.notifier);
        await settings.updateSettingsBasedOnFlowLine();
        if (!offlineMode) {
          prefs.setInt(
            lastFlowlineUpdateKey,
            DateTime.now().millisecondsSinceEpoch,
          );
        }
      } catch (e, stack) {
        // Cached flowline may be from an incompatible older/newer schema; skip this write rather than crash startup.
        AppLog.error('Failed to parse/save flowline: $e');
        await DesktopErrorLogger().logError(
          'FlowlineService.saveFlowline',
          e,
          stack,
        );
      }
    } else {
      AppLog.warning('Flowline is empty, cannot save');
    }
  }

  @override
  Future<FlowlineSettings> getFlowlineSettings() async =>
      await getSavedFlowlineSettings() ??
      FlowlineSettings(disabledAdmob: [], baseUrls: []);

  @override
  Future<FlowlineSettings?> getSavedFlowlineSettings() =>
      readSavedFlowlineSettings(_secureStorage);
}
