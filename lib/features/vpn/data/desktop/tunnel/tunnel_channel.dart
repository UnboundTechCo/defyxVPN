import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_link.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_process_watch.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_requests.dart';

/// The app's end of the loopback link to the elevated tunnel process: it
/// accepts one connection that greets it with the session token, then
/// carries commands and their replies.
class TunnelChannel {
  TunnelChannel({required this.onMessage, required this.onDropped});

  /// An authenticated message that is not a reply.
  final void Function(Map<String, dynamic> message) onMessage;

  /// The authenticated link dropped.
  final void Function() onDropped;

  final TunnelRequests _requests = TunnelRequests();
  ServerSocket? _server;
  TunnelLink? _link;
  String? _token;
  Completer<bool>? _handshake;

  bool get isConnected => _link != null;

  /// Binds a loopback port and returns the session the process needs.
  Future<TunnelSession> open() async {
    final ServerSocket server = await ServerSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    _server = server;
    _token = TunnelSession.createToken();
    return TunnelSession(port: server.port, token: _token!);
  }

  /// Starts accepting the process's connection; [handshake] completes with
  /// true once it has greeted with the token.
  void accept(Completer<bool> handshake) {
    _handshake = handshake;
    _server?.listen(_onConnection, onError: (_) {});
  }

  /// Sends command [name] and waits for its reply.
  Future<Map<String, dynamic>> request(
    String name, [
    Map<String, dynamic> arguments = const <String, dynamic>{},
  ]) {
    final TunnelLink? link = _link;
    if (link == null) {
      return Future<Map<String, dynamic>>.error(
        StateError('the tunnel process is not connected'),
      );
    }
    return _requests.send(link, name, arguments);
  }

  /// Drops the link and the port, forgetting the waiting commands.
  Future<void> close() async {
    final TunnelLink? link = _link;
    _link = null;
    _handshake = null;
    _token = null;
    _requests.clear();
    await link?.dispose();
    await _server?.close();
    _server = null;
  }

  void _onConnection(Socket socket) {
    if (!socket.remoteAddress.isLoopback || _link != null) {
      socket.destroy();
      return;
    }

    final TunnelLink link = TunnelLink(socket);
    bool authenticated = false;

    link.messages.listen(
      (Map<String, dynamic> message) {
        if (!authenticated) {
          if (isTunnelHello(message, _token)) {
            authenticated = true;
            _link = link;
            final Completer<bool>? handshake = _handshake;
            if (handshake != null && !handshake.isCompleted) {
              handshake.complete(true);
            }
          } else {
            link.dispose();
          }
          return;
        }
        if (message['type'] == 'reply') {
          _requests.answer(message);
        } else {
          onMessage(message);
        }
      },
      onDone: () => _onDisconnected(link),
      onError: (_) => _onDisconnected(link),
    );
  }

  void _onDisconnected(TunnelLink link) {
    if (_link != link) return;
    _link = null;
    _requests.failAll(StateError('the tunnel process disconnected'));
    onDropped();
  }
}
