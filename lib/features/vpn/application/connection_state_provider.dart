import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/vpn/data/app_traffic.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tray_state_sync.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'dart:async';

enum ConnectionStatus {
  disconnecting,
  disconnected,
  loading,
  connected,
  analyzing,
  error,
  noInternet,
  coreDown,
}

// Extension to convert ConnectionStatus to int for storage
extension ConnectionStatusExtension on ConnectionStatus {
  int toInt() {
    return index;
  }

  static ConnectionStatus fromInt(int value) {
    return ConnectionStatus.values[value];
  }

  bool get isVpnRunning =>
      this == ConnectionStatus.connected ||
      this == ConnectionStatus.analyzing ||
      this == ConnectionStatus.loading;
}

class ConnectionState {
  final ConnectionStatus status;
  final DateTime? connectedAt;

  /// Whether the error is that no method connected; it can have other causes.
  final bool everyMethodFailed;

  const ConnectionState({
    this.status = ConnectionStatus.disconnected,
    this.connectedAt,
    this.everyMethodFailed = false,
  });
}

final connectionStateProvider =
    NotifierProvider<ConnectionStateNotifier, ConnectionState>(
      ConnectionStateNotifier.new,
    );

/// Goes up by one each time the system says that its VPN is down while the
/// app still connects. AppleTunnelWatch acts on it; on Android the tunnel
/// only opens after the core connected.
final tunnelEndsWhileConnectingProvider = StateProvider<int>((ref) => 0);

class ConnectionStateNotifier extends Notifier<ConnectionState> {
  static const String _connectionStatusKey = 'connection_status';
  static const String _connectedAtKey = 'connected_at';

  // Method channel for receiving events from iOS
  static const EventChannel _eventChannel = EventChannel(
    'com.defyx.vpn_events',
  );

  StreamSubscription? _eventSubscription;

  @override
  set state(ConnectionState value) {
    AppTraffic.setConnected(value.status == ConnectionStatus.connected);
    super.state = value;
    DesktopTrayStateSync.sync(value.status.name);
  }

  @override
  ConnectionState build() {
    // The initial state doesn't go through the state setter, as before.
    _initVpnStatusListener();
    ref.onDispose(() => _eventSubscription?.cancel());
    return const ConnectionState();
  }

  // Initialize the listener for VPN status events from native side
  Future<void> _initVpnStatusListener() async {
    _eventSubscription = _eventChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        if (event is Map) {
          // Cast to Map<String, dynamic> to work with the event
          final Map<String, dynamic> statusEvent = Map<String, dynamic>.from(
            event,
          );

          // Check if this is a status event
          if (statusEvent.containsKey('status')) {
            final String vpnStatus = statusEvent['status'] as String;
            AppLog.debug('VPN status: $vpnStatus');
            if (vpnStatus != 'disconnected') return;
            switch (state.status) {
              case ConnectionStatus.connected:
                setDisconnected();
              case ConnectionStatus.analyzing:
                ref.read(tunnelEndsWhileConnectingProvider.notifier).state++;
              default:
                break;
            }
          }
        }
      },
      onError: (dynamic error) {
        AppLog.error('Error from VPN event channel: $error');
        // On error, assume we're disconnected
        setDisconnected();
      },
    );
  }

  // Save the current connection state to SharedPreferences
  Future<void> _saveState() async {
    // coreDown is transient — never persist it across launches.
    if (state.status == ConnectionStatus.coreDown) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_connectionStatusKey, state.status.toInt());
      final connectedAt = state.connectedAt;
      if (connectedAt != null) {
        await prefs.setInt(_connectedAtKey, connectedAt.millisecondsSinceEpoch);
      } else {
        await prefs.remove(_connectedAtKey);
      }
      AppLog.debug('Saved connection state: ${state.status}');
    } catch (e) {
      AppLog.error('Error saving connection state: $e');
    }
  }

  void setLoading() => _setStatus(ConnectionStatus.loading);

  void setConnected() {
    if (state.status == ConnectionStatus.connected) return;
    _setStatus(ConnectionStatus.connected, connectedAt: DateTime.now());
  }

  Future<void> restoreConnected() async {
    if (state.status == ConnectionStatus.connected) return;
    final prefs = await SharedPreferences.getInstance();
    final storedMs = prefs.getInt(_connectedAtKey);
    final connectedAt = storedMs != null
        ? DateTime.fromMillisecondsSinceEpoch(storedMs)
        : DateTime.now();
    _setStatus(ConnectionStatus.connected, connectedAt: connectedAt);
  }

  void setDisconnected() => _setStatus(ConnectionStatus.disconnected);

  void setDisconnecting() => _setStatus(ConnectionStatus.disconnecting);

  void setError({bool everyMethodFailed = false}) =>
      _setStatus(ConnectionStatus.error, everyMethodFailed: everyMethodFailed);

  void setNoInternet() => _setStatus(ConnectionStatus.noInternet);

  void setAnalyzing() => _setStatus(ConnectionStatus.analyzing);

  void setCoreDown() {
    state = const ConnectionState(status: ConnectionStatus.coreDown);
  }

  void _setStatus(
    ConnectionStatus status, {
    DateTime? connectedAt,
    bool everyMethodFailed = false,
  }) {
    state = ConnectionState(
      status: status,
      connectedAt: connectedAt,
      everyMethodFailed: everyMethodFailed,
    );
    _saveState();
  }
}

/// The background the screens show for a connection status.
extension ConnectionBackgroundTone on ConnectionStatus {
  BackgroundTone get backgroundTone => switch (this) {
    ConnectionStatus.connected => BackgroundTone.connected,
    ConnectionStatus.noInternet => BackgroundTone.noInternet,
    ConnectionStatus.error => BackgroundTone.error,
    ConnectionStatus.loading ||
    ConnectionStatus.analyzing => BackgroundTone.connecting,
    ConnectionStatus.coreDown => BackgroundTone.coreDown,
    ConnectionStatus.disconnected ||
    ConnectionStatus.disconnecting => BackgroundTone.readyToConnect,
  };
}
