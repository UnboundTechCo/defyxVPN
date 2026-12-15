import 'dart:io';

import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a tap on the tile asked the app to do.
enum VpnTileAction { connect, disconnect }

/// The tile's request, waiting for the main screen. It carries it out as a
/// tap on the connect button would, and clears it.
final vpnTileActionProvider = StateProvider<VpnTileAction?>((ref) => null);

/// The VPN switch outside the app: Android's Quick Settings tile
/// (VpnTileService) and the Control Center control on iOS and macOS
/// (DefyxControls).
///
/// Connecting from it opens the app. Disconnecting does too, for the ad
/// shown there, except for premium users (no ads): theirs disconnects
/// without opening the app. So it is told who is premium.
class VpnTile {
  VpnTile._();

  static const _channel = MethodChannel('com.defyx.vpn');
  // iOS and macOS say here when the control left a request.
  static const _controlChannel = MethodChannel('com.defyx.vpn_control');
  static AppLifecycleListener? _lifecycle;

  static void attach(WidgetRef ref) {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
      return;
    }

    ref.listenManual(premiumStatusProvider, (_, premium) {
      // Unknown just after launch: the tile keeps the last answer.
      if (premium == null) return;
      _channel
          .invokeMethod('setTilePremium', {'premium': premium})
          .catchError((Object e) => debugPrint('setTilePremium failed: $e'));
    }, fireImmediately: true);

    // A tap that started the app, then any that brings it back to front.
    _take(ref);
    _lifecycle ??= AppLifecycleListener(onResume: () => _take(ref));
    // And one while the app is already in front: on the Mac, clicking the
    // control in the menu bar leaves the app in front, so it never resumes.
    _controlChannel.setMethodCallHandler((call) async {
      if (call.method == 'requestLeft') await _take(ref);
    });
  }

  static Future<void> _take(WidgetRef ref) async {
    final String? name;
    try {
      name = await _channel.invokeMethod<String>('takeTileAction');
    } on PlatformException catch (e) {
      debugPrint('takeTileAction failed: $e');
      return;
    }
    final action = VpnTileAction.values.asNameMap()[name];
    if (action == null) return;

    ref.read(vpnTileActionProvider.notifier).state = action;
    // Carried out on the main screen. The splash screen goes there by itself.
    final route = Uri.tryParse(ref.read(currentRouteProvider))?.path;
    if (route != DefyxVPNRoutes.splash.route &&
        route != DefyxVPNRoutes.main.route) {
      ref.read(routerProvider).go(DefyxVPNRoutes.main.route);
    }
  }
}
