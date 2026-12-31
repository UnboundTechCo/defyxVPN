import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/speed_test/application/speed_test_run.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What ends a running test besides a tap on its gauge: the VPN changes
/// state, the user goes to another page, or another app covers this one.
class SpeedTestInterruptions {
  SpeedTestInterruptions(this._ref, {required void Function() onInterrupted})
    : _onInterrupted = onInterrupted;

  final Ref _ref;
  final void Function() _onInterrupted;
  ProviderSubscription<ConnectionStatus>? _connection;
  ProviderSubscription<String>? _page;
  AppLifecycleListener? _lifecycle;

  /// From the start of a test until [end].
  void watch() {
    end();
    _connection = _ref.listen(
      connectionStateProvider.select((connection) => connection.status),
      (previous, next) {
        if (speedTestInterrupted(previous, next)) {
          _interrupt('the connection is ${next.name}');
        }
      },
    );
    _page = _ref.listen(currentRouteProvider, (_, route) {
      if (Uri.tryParse(route)?.path != DefyxVPNRoutes.speedTest.route) {
        _interrupt('the user went to another page');
      }
    });
    // Not when the app only turns inactive: the notification shade and system
    // dialogs do that too.
    _lifecycle = AppLifecycleListener(
      onHide: () => _interrupt('the app is out of sight'),
    );
  }

  void end() {
    _connection?.close();
    _connection = null;
    _page?.close();
    _page = null;
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  void _interrupt(String reason) {
    AppLog.warning('Speed test stopped: $reason');
    _onInterrupted();
  }
}
