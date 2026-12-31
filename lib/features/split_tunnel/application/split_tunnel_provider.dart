import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_interface.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/split_tunnel/application/geo_site_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_selection_import.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/installed_app.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/popular_apps.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_path_validation.dart';

class SplitTunnelNotifier extends Notifier<SplitTunnelConfig> {
  late ISecureStorage _storage;
  late Future<void> _ready;

  @override
  SplitTunnelConfig build() {
    _storage = ref.read(secureStorageProvider);
    // Sets the state once storage is read, after build returns.
    _ready = _load();
    return const SplitTunnelConfig();
  }

  Future<SplitTunnelConfig> loadedConfig() async {
    await _ready;
    return state;
  }

  /// The saved config as the tunnel takes it, with the picked country's
  /// sites (see [withGeoSites]).
  Future<SplitTunnelConfig> tunnelConfig() async {
    final config = await loadedConfig();
    if (!config.excludesGeoSite) return config;
    return withGeoSites(
      config,
      await ref.read(geoSiteRepositoryProvider).cached(),
    );
  }

  /// Keeps the picked country's sites fresh. Called once connected, so the
  /// request reaches the backend even where it is blocked.
  Future<void> refreshGeoSites() async {
    if ((await loadedConfig()).geoSite == null) return;
    await ref.read(geoSiteRepositoryProvider).refreshIfStale();
  }

  Future<void> _load() async {
    try {
      final raw = await _storage.read(SettingsStorageKey.splitTunnel);
      if (raw == null) return;
      state = SplitTunnelConfig.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (e) {
      AppLog.error('Failed to load split tunnel settings: $e');
    }
  }

  Future<void> _update(SplitTunnelConfig config) async {
    state = config;
    try {
      await _storage.write(
        SettingsStorageKey.splitTunnel,
        jsonEncode(config.toJson()),
      );
    } catch (e) {
      AppLog.error('Failed to save split tunnel settings: $e');
    }
  }

  Future<void> setMode(SplitTunnelMode mode) async {
    await _ready;
    if (mode == state.mode) return;
    await _update(state.copyWith(mode: mode));
  }

  /// Picks the country whose sites skip the tunnel, and switches to the
  /// exclude mode: the only one that leaves its sites out. Null picks none
  /// and keeps the mode.
  Future<void> setGeoSite(String? countryCode) async {
    await _ready;
    final picked = state.withGeoSite(countryCode);
    final next = countryCode == null
        ? picked
        : picked.copyWith(mode: SplitTunnelMode.excludeSelected);
    if (next.geoSite == state.geoSite && next.mode == state.mode) return;
    await _update(next);
  }

  Future<bool> addRule(SplitTunnelRuleType type, String value) async {
    await _ready;
    final normalized = SplitTunnelRule.normalize(type, value);
    if (normalized == null) return false;

    final rule = SplitTunnelRule(type: type, value: normalized);
    if (state.rules.contains(rule)) return false;

    await _update(state.copyWith(rules: [...state.rules, rule]));
    return true;
  }

  Future<void> removeRule(SplitTunnelRule rule) async {
    await _ready;
    await _update(
      state.copyWith(rules: state.rules.where((r) => r != rule).toList()),
    );
  }

  Future<bool> addApp(String value) async {
    await _ready;
    final entry = _normalizeAppEntry(value);
    if (entry.isEmpty ||
        !_isValidAppPath(entry) ||
        state.apps.contains(entry)) {
      return false;
    }

    await _update(state.copyWith(apps: [...state.apps, entry]));
    return true;
  }

  Future<void> removeApp(String app) async {
    await _ready;
    await _update(
      state.copyWith(apps: state.apps.where((a) => a != app).toList()),
    );
  }

  Future<void> toggleApp(String packageName) async {
    await _ready;
    if (state.apps.contains(packageName)) {
      await removeApp(packageName);
    } else {
      await _update(state.copyWith(apps: [...state.apps, packageName]));
    }
  }

  Future<void> importSelection(SplitTunnelSelectionImport selection) async {
    await _ready;
    final apps = selection.hasAppsSection
        ? selection.apps
              .map(_normalizeAppEntry)
              .where((a) => a.isNotEmpty)
              .toList()
        : null;
    final next = applySplitTunnelSelection(state, selection, apps: apps);
    await _update(next);
  }

  String _normalizeAppEntry(String value) {
    final trimmed = value.trim();
    return Platform.isWindows ? trimmed.replaceAll('\\', '/') : trimmed;
  }

  bool _isValidAppPath(String value) =>
      Platform.isWindows ? isValidWindowsPath(value) : isValidLinuxPath(value);
}

final splitTunnelProvider =
    NotifierProvider<SplitTunnelNotifier, SplitTunnelConfig>(
      SplitTunnelNotifier.new,
    );

final installedAppsProvider = FutureProvider.autoDispose<List<InstalledApp>>((
  ref,
) async {
  if (Platform.isIOS || Platform.isMacOS) return _popularApps();
  final apps = await VpnPorts.installedApps.getInstalledApps();
  return [...apps]
    ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
});

final appIconProvider = FutureProvider.family<Uint8List?, String>(
  (ref, packageName) => VpnPorts.installedApps.getAppIcon(packageName),
);

Future<List<InstalledApp>> _popularApps() {
  return Future.wait([
    for (final app in popularApps)
      rootBundle
          .load(app.iconAsset)
          .then(
            (data) => InstalledApp(
              name: app.name,
              packageName: app.id,
              iconSvg: data.buffer.asUint8List(),
            ),
          ),
  ]);
}
