import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the core last found the connection in use, from its
/// `Data: Connection quality: <quality>` message: while connected, it
/// checks the connection now and then. Cores that don't check leave it
/// [unknown]. Not stored, not sent anywhere.
enum CoreConnectionQuality {
  ok,
  slow,
  unknown;

  static const prefix = 'Data: Connection quality: ';

  /// The quality a core message names, or null for any other message.
  static CoreConnectionQuality? fromMessage(String msg) {
    if (!msg.startsWith(prefix)) return null;
    return switch (msg.substring(prefix.length).trim()) {
      'ok' => ok,
      'slow' => slow,
      _ => unknown,
    };
  }

  /// Whether [msg] says another connection is starting, or the one in use
  /// moved to another config, whose quality isn't known yet.
  static bool startsAnew(String msg) =>
      msg.startsWith('Data: VPN connecting') ||
      msg.startsWith('Data: Config item: ');
}

final coreConnectionQualityProvider = StateProvider<CoreConnectionQuality>(
  (ref) => CoreConnectionQuality.unknown,
);

/// Whether the next config was offered while the connection is slow: once
/// for each time it turns slow. It starts afresh whenever the quality
/// changes, so the core repeating that it is slow offers nothing new.
final slowConnectionOfferedProvider = StateProvider<bool>((ref) {
  ref.watch(coreConnectionQualityProvider);
  return false;
});
