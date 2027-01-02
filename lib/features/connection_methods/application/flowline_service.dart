import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_service_interface.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_settings.dart';
import 'package:defyx_vpn/features/connection_methods/domain/imported_plan.dart';
import 'package:defyx_vpn/features/connection_methods/application/account_methods_filter.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_loading.dart';
import 'package:defyx_vpn/features/connection_methods/application/imported_methods.dart';
import 'package:defyx_vpn/features/connection_methods/application/imported_plan_methods.dart';
import 'package:defyx_vpn/features/connection_methods/application/saved_flowline.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_settings_reader.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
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

  late final _saved = SavedFlowline(
    _secureStorage,
    onSettingsSaved: () {
      // The premium API's base URL can come from the flowline settings.
      _container.invalidate(premiumApiServiceProvider);
      _container.read(flowlineSettingsRevisionProvider.notifier).state++;
    },
    onMethodsSaved: () => _container
        .read(settingsProvider.notifier)
        .updateSettingsBasedOnFlowLine(),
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

  @override
  Future<void> dropAccountMethods() => _saved.dropAccountMethods();

  @override
  Future<void> removeImported({String? planId}) => _saved.change(
    'removeImported',
    (saved) => planId == null
        ? withoutImportedMethods(saved)
        : withoutImportedPlan(saved, planId),
  );

  @override
  Future<List<ImportedPlan>> importedPlans(String method) async =>
      plansToAskAbout(await _saved.methods(), method);

  @override
  Future<void> countedAs(
    String planId,
    int deviceId, {
    List<Map<String, dynamic>> current = const [],
  }) => _saved.change(
    'countedAs',
    (saved) => withCurrentPlan(
      withImportedDevice(saved, planId, deviceId),
      planId,
      current,
      deviceId,
    ),
  );

  @override
  Future<String> decodeAndVerifyFlowline(String flowLine) =>
      _vpnBridge.decodeAndVerifyFlowline(flowLine);

  @override
  Future<void> saveFlowline({
    required bool offlineMode,
    bool forceUpdate = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final lastFlowlineUpdate = prefs.getInt(lastFlowlineUpdateKey) ?? 0;
    final shouldUpdate =
        (DateTime.now().millisecondsSinceEpoch - lastFlowlineUpdate) >
        _updateFlowlinePerios;
    if (!shouldUpdate && !offlineMode && !forceUpdate) {
      return;
    }
    await _whileLoading(() => _load(prefs, offlineMode));
  }

  Future<void> _load(SharedPreferences prefs, bool offlineMode) async {
    final flowLine = offlineMode
        ? await getCachedFlowLine()
        : await getFlowline();
    if (flowLine.isEmpty) {
      AppLog.warning('Flowline is empty, cannot save');
      return;
    }
    final methods = await _saved.save(flowLine, fetched: !offlineMode);
    if (methods != null && !offlineMode) {
      await prefs.setInt(
        lastFlowlineUpdateKey,
        DateTime.now().millisecondsSinceEpoch,
      );
    }
  }

  @override
  Future<FlowlineImport> importFile(String content) => _whileLoading(() async {
    final flowLine = await decodeAndVerifyFlowline(content.trim());
    final methods = flowLine.isEmpty
        ? null
        : await _saved.save(flowLine, fetched: false, isImport: true);
    if (methods == null) return FlowlineImport.unreadable;

    final now = DateTime.now();
    return accountMethodsOf(methods).any((method) => !hasExpired(method, now))
        ? FlowlineImport.configs
        : FlowlineImport.noConfigs;
  });

  Future<T> _whileLoading<T>(Future<T> Function() load) =>
      _container.read(flowlineLoadingProvider.notifier).track(load);

  @override
  Future<FlowlineSettings> getFlowlineSettings() async =>
      await getSavedFlowlineSettings() ??
      FlowlineSettings(disabledAdmob: [], baseUrls: []);

  @override
  Future<FlowlineSettings?> getSavedFlowlineSettings() =>
      readSavedFlowlineSettings(_secureStorage);
}
