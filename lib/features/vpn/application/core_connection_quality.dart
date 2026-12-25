import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How the core last found the connection in use, from its
/// `Data: Connection quality: <quality>` message: while connected, it
/// checks the connection now and then. [dead] carries nothing any more; the
/// core leaves it as it is, and the user is offered the next config. Cores
/// that don't check leave it [unknown]. Not stored, not sent anywhere.
enum CoreConnectionQuality {
  ok,
  slow,
  dead,
  unknown;

  static const prefix = 'Data: Connection quality: ';

  /// The quality a core message names, or null for any other message.
  static CoreConnectionQuality? fromMessage(String msg) {
    if (!msg.startsWith(prefix)) return null;
    return switch (msg.substring(prefix.length).trim()) {
      'ok' => ok,
      'slow' => slow,
      'dead' => dead,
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

/// Whether the next config was offered while the connection is slow or dead:
/// once for each time it turns so. It starts afresh whenever the quality
/// changes, so the core repeating itself offers nothing new.
final nextConfigOfferedProvider = StateProvider<bool>((ref) {
  ref.watch(coreConnectionQualityProvider);
  return false;
});
