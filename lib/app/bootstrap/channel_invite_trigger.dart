import 'dart:async';

import 'package:defyx_vpn/app/bootstrap/channel_invite_record.dart';
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/app/shell/channel_invite_dialog.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shows the invitation to our Telegram channel, once, after a connect:
/// Telegram opens through the VPN then, also where it is blocked.
///
/// It never interrupts: with another page or dialog open, or the app in the
/// background, it waits for a later connect.
class ChannelInviteTrigger {
  ChannelInviteTrigger._(this._ref);

  /// After the connect's own notices (Private DNS), which go first.
  static const delay = Duration(seconds: 3);

  final WidgetRef _ref;
  Timer? _timer;

  /// Once, from the app's initState. TVs have no Telegram.
  static void attach(WidgetRef ref) {
    if (TvSupport.isTv) return;
    final trigger = ChannelInviteTrigger._(ref);
    ref.listenManual(
      connectionStateProvider.select((s) => s.status),
      (_, status) => trigger._follow(status),
      fireImmediately: true,
    );
  }

  void _follow(ConnectionStatus status) {
    _timer?.cancel();
    if (status != ConnectionStatus.connected) return;
    _timer = Timer(delay, () => unawaited(_invite()));
  }

  Future<void> _invite() async {
    try {
      final record = ChannelInviteRecord(await SharedPreferences.getInstance());
      if (!await record.isDue(DateTime.now()) || !_isUndisturbed) return;
      await record.markShown();

      final context = rootNavigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      await ChannelInviteDialog.show(context);
    } catch (e) {
      AppLog.error('Channel invite failed: $e');
    }
  }

  /// Still connected, with the main page in front and nothing over it.
  bool get _isUndisturbed {
    if (!_ref.context.mounted) return false;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    return _ref.read(connectionStateProvider).status ==
            ConnectionStatus.connected &&
        (lifecycle == null || lifecycle == AppLifecycleState.resumed) &&
        _ref.read(topPageProvider).location == DefyxVPNRoutes.main.route &&
        _isPageOnTop;
  }

  /// Dialogs and full-screen views are pushed over the router's pages.
  static bool get _isPageOnTop {
    Route<void>? top;
    // Looks at the top route only: true stops before anything is popped.
    rootNavigatorKey.currentState?.popUntil((route) {
      top = route;
      return true;
    });
    return top?.settings is Page;
  }
}
