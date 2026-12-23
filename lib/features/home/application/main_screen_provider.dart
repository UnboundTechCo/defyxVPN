import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:defyx_vpn/features/vpn/application/vpn.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

final pingLoadingProvider = StateProvider<bool>((ref) => false);
final flagLoadingProvider = StateProvider<bool>((ref) => false);

final pingProvider = StateProvider<String>((ref) => '0');
final flagProvider = FutureProvider<String>((ref) async {
  final isLoading = ref.watch(flagLoadingProvider);
  final network = VpnPorts.network;

  if (isLoading) {
    final flag = await network.getFlag();
    ref.read(flagLoadingProvider.notifier).state = false;
    return flag.toLowerCase();
  }
  return (await network.getFlag()).toLowerCase();
});

class MainScreenLogic {
  final WidgetRef ref;

  MainScreenLogic(this.ref);

  Future<void> refreshPing() async {
    await VPN(ProviderScope.containerOf(ref.context)).refreshPing();
  }

  Future<void> connectOrDisconnect() async {
    final connectionNotifier = ref.read(connectionStateProvider.notifier);

    try {
      final vpn = VPN(ProviderScope.containerOf(ref.context));
      await vpn.handleConnectionButton(ref);
    } catch (e) {
      connectionNotifier.setDisconnected();
    }
  }

  Future<bool> move(ConfigMove move) async {
    try {
      return await VPN(ProviderScope.containerOf(ref.context)).move(move);
    } catch (e) {
      AppLog.error('Config move failed: $e');
      return false;
    }
  }

  Future<void> checkAndReconnect() async {
    final connectionState = ref.read(connectionStateProvider);
    if (connectionState.status == ConnectionStatus.connected) {
      // await connectOrDisconnect();
    }
  }

  Future<void> checkAndShowPrivacyNotice(Function showDialog) async {
    final prefs = await SharedPreferences.getInstance();
    final bool privacyNoticeShown =
        prefs.getBool('privacy_notice_shown') ?? false;
    if (!privacyNoticeShown) {
      showDialog();
    }
  }

  Future<void> markPrivacyNoticeShown() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('privacy_notice_shown', true);
  }

  Future<void> triggerAutoConnectIfEnabled() async {
    final container = ProviderScope.containerOf(ref.context);
    final prefs = await SharedPreferences.getInstance();
    final autoConnectEnabled = prefs.getBool('auto_connect_enabled') ?? false;

    if (autoConnectEnabled) {
      final connectionState = ref.read(connectionStateProvider);
      if (connectionState.status == ConnectionStatus.disconnected) {
        final vpn = VPN(container);
        await vpn.autoConnect();
      }
    }
  }

  /// Ends the VPN before an installer replaces the app (desktop): the
  /// normal disconnect also resets the system proxy it set.
  Future<void> disconnectBeforeUpdate() =>
      VPN(ProviderScope.containerOf(ref.context)).disconnectIfRunning(ref);

  Future<UpdateCheck> checkForUpdate() async {
    final storage = ref.read(secureStorageProvider);

    final packageInfo = await PackageInfo.fromPlatform();
    final apiVersionParameters = await storage.readMap(apiVersionParametersKey);

    final changeLog = apiVersionParameters['changeLog'];
    return (
      prompt: updatePromptFor(
        installed: parseAppVersion(packageInfo.version),
        minimum: parseAppVersion(apiVersionParameters['minForcedVersion']),
        recommended: parseAppVersion(
          apiVersionParameters['recommendedVersion'],
        ),
        latest: parseAppVersion(apiVersionParameters['api_app_version']),
      ),
      changeLog: changeLog is List ? changeLog : null,
    );
  }
}
