import 'dart:async';

import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_link.dart';

/// The commands sent to the tunnel process that still wait for a reply.
class TunnelRequests {
  TunnelRequests({this.timeout = const Duration(seconds: 45)});

  final Duration timeout;

  final Map<int, Completer<Map<String, dynamic>>> _pending =
      <int, Completer<Map<String, dynamic>>>{};
  int _nextId = 1;

  int get pendingCount => _pending.length;

  /// Sends command [name] over [link] and waits for its reply.
  Future<Map<String, dynamic>> send(
    TunnelLink link,
    String name, [
    Map<String, dynamic> arguments = const <String, dynamic>{},
  ]) {
    final int id = _nextId++;
    final Completer<Map<String, dynamic>> completer =
        Completer<Map<String, dynamic>>();
    _pending[id] = completer;
    link.send(<String, dynamic>{
      'type': 'command',
      'id': id,
      'name': name,
      ...arguments,
    });

    return completer.future.timeout(
      timeout,
      onTimeout: () {
        _pending.remove(id);
        throw TimeoutException('the tunnel did not answer "$name" in time');
      },
    );
  }

  /// Hands a `reply` message to the command waiting for it.
  void answer(Map<String, dynamic> message) {
    final dynamic id = message['id'];
    final Completer<Map<String, dynamic>>? completer = _pending.remove(id);
    if (completer != null && !completer.isCompleted) {
      completer.complete(message);
    }
  }

  /// Fails every waiting command with [error] and forgets them.
  void failAll(Object error) {
    for (final Completer<Map<String, dynamic>> completer in _pending.values) {
      if (!completer.isCompleted) completer.completeError(error);
    }
    _pending.clear();
  }

  /// Forgets every waiting command without answering it.
  void clear() => _pending.clear();
}
