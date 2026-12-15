import 'package:defyx_vpn/features/vpn/data/app_traffic.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:flutter/rendering.dart';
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

  const ConnectionState({this.status = ConnectionStatus.disconnected});

  ConnectionState copyWith({ConnectionStatus? status}) {
    return ConnectionState(status: status ?? this.status);
  }
}

final connectionStateProvider =
    StateNotifierProvider<ConnectionStateNotifier, ConnectionState>((ref) {
      return ConnectionStateNotifier();
    });

class ConnectionStateNotifier extends StateNotifier<ConnectionState> {
  static const String _connectionStatusKey = 'connection_status';

  // Method channel for receiving events from iOS
  static const EventChannel _eventChannel = EventChannel(
    'com.defyx.vpn_events',
  );

  StreamSubscription? _eventSubscription;

  @override
  set state(ConnectionState value) {
    AppTraffic.setConnected(value.status == ConnectionStatus.connected);
    super.state = value;
  }

  ConnectionStateNotifier() : super(const ConnectionState()) {
    // Initialize VPN status listener first, then load saved state
    _initVpnStatusListener();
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
            debugPrint('VPN status: $vpnStatus');
            // Update the state based on the VPN status from iOS
            switch (state.status) {
              case ConnectionStatus.analyzing:
                break;
              case ConnectionStatus.error:
                break;
              case ConnectionStatus.noInternet:
                break;
              case ConnectionStatus.connected:
                if (vpnStatus == "disconnected") {
                  setDisconnected();
                }
                break;
              default:
                break;
            }
          }
        }
      },
      onError: (dynamic error) {
        debugPrint('Error from VPN event channel: $error');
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
      debugPrint('Saved connection state: ${state.status}');
    } catch (e) {
      debugPrint('Error saving connection state: $e');
    }
  }

  void setLoading() {
    state = state.copyWith(status: ConnectionStatus.loading);
    _saveState();
  }

  void setConnected() {
    state = state.copyWith(status: ConnectionStatus.connected);
    _saveState();
  }

  void setDisconnected() {
    state = state.copyWith(status: ConnectionStatus.disconnected);
    _saveState();
  }

  void setDisconnecting() {
    state = state.copyWith(status: ConnectionStatus.disconnecting);
    _saveState();
  }

  void setError() {
    state = state.copyWith(status: ConnectionStatus.error);
    _saveState();
  }

  void setNoInternet() {
    state = state.copyWith(status: ConnectionStatus.noInternet);
    _saveState();
  }

  void setAnalyzing() {
    state = state.copyWith(status: ConnectionStatus.analyzing);
    _saveState();
  }

  void setCoreDown() {
    state = state.copyWith(status: ConnectionStatus.coreDown);
  }

  @override
  void dispose() {
    // Cancel the subscription when the notifier is disposed
    _eventSubscription?.cancel();
    super.dispose();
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
