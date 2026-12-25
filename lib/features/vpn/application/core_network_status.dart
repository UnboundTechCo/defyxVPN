import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the core last found of the network itself, from its
/// `Data: Network status: <status>` message. Cores that don't send it
/// leave it [unknown]. Not stored, not sent anywhere.
enum CoreNetworkStatus {
  ok,
  udpBlocked,
  internationalCut,
  offline,
  unknown;

  static const prefix = 'Data: Network status: ';

  /// The status a core message names, or null for any other message.
  static CoreNetworkStatus? fromMessage(String msg) {
    if (!msg.startsWith(prefix)) return null;
    return switch (msg.substring(prefix.length).trim()) {
      'ok' => ok,
      'udp_blocked' => udpBlocked,
      'international_cut' => internationalCut,
      'offline' => offline,
      _ => unknown,
    };
  }
}

final coreNetworkStatusProvider = StateProvider<CoreNetworkStatus>(
  (ref) => CoreNetworkStatus.unknown,
);
