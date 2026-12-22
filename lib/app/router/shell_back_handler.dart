import 'dart:io';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/vpn/data/vpn_bridge.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Makes the system Back button step back through the app instead of closing
/// it: Settings and Speed Test go Home, the Premium marketplace goes to
/// Premium (or, opened over Settings, pops back there) and Split Tunnel goes
/// to Settings. (Premium itself sits over the
/// shell and closes by popping.) Home leaves the app only on a
/// second Back press shortly after the first, which shows an exit hint
/// instead. An open Defyx Assistant chat closes first.
///
/// The top-level screens are opened with `go`, so there is no route to pop;
/// go_router then asks the shell's route, which honors this [PopScope].
/// Screens pushed on top (e.g. Split Tunnel via `push`) still pop normally.
class ShellBackHandler extends ConsumerStatefulWidget {
  const ShellBackHandler({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ShellBackHandler> createState() => _ShellBackHandlerState();
}

class _ShellBackHandlerState extends ConsumerState<ShellBackHandler> {
  static const Duration _exitWindow = Duration(seconds: 2);

  DateTime? _lastExitAttempt;

  static String? _parentOf(String path) {
    if (path == DefyxVPNRoutes.main.route) return null;
    if (path == DefyxVPNRoutes.premiumMarketplace.route) {
      return DefyxVPNRoutes.premium.route;
    }
    if (path.startsWith('${DefyxVPNRoutes.settings.route}/')) {
      return DefyxVPNRoutes.settings.route;
    }
    return DefyxVPNRoutes.main.route;
  }

  @override
  Widget build(BuildContext context) {
    final parent = _parentOf(GoRouterState.of(context).uri.path);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (ref.read(assistantOpenProvider)) {
          ref.read(assistantOpenProvider.notifier).state = false;
        } else if (parent != null) {
          context.go(parent);
        } else {
          _confirmExit();
        }
      },
      child: widget.child,
    );
  }

  /// Android: to the background rather than closed. Closing threw away the
  /// Flutter side, and with it the ad shown at the connect tap; reopening
  /// while connected could not get it back. Elsewhere (and if that fails):
  /// close as before.
  Future<void> _leaveApp() async {
    if (Platform.isAndroid) {
      try {
        await VpnBridge().moveToBackground();
        return;
      } catch (e) {
        AppLog.error('moveToBackground failed: $e');
      }
    }
    SystemNavigator.pop();
  }

  void _confirmExit() {
    final now = DateTime.now();
    final last = _lastExitAttempt;
    if (last != null && now.difference(last) < _exitWindow) {
      _leaveApp();
      return;
    }
    _lastExitAttempt = now;
    ToastUtil.showToast(
      AppLocalizations.of(context).pressBackAgainToExit,
      duration: _exitWindow,
    );
  }
}
