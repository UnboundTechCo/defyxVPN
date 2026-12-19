// Characterization: the desktop tunnel's IPC framing (one JSON object per
// line over a loopback socket) and DesktopTunnel's public API where the
// platform has no tunnel. Pins both before desktop_tunnel.dart is split.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/desktop_tunnel.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_link.dart';
import 'package:flutter_test/flutter_test.dart';

/// A connected pair of loopback sockets: [app] is wrapped in a TunnelLink,
/// [peer] plays the tunnel process.
Future<(TunnelLink, Socket)> _linkPair() async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final accepted = server.first;
  final peer = await Socket.connect(InternetAddress.loopbackIPv4, server.port);
  final app = await accepted;
  await server.close();
  return (TunnelLink(app), peer);
}

void main() {
  group('TunnelSession', () {
    test('round-trips port and token through JSON', () {
      const session = TunnelSession(port: 4242, token: 'abc');
      final json = jsonDecode(jsonEncode(session.toJson()));
      expect(json, {'port': 4242, 'token': 'abc'});
      final back = TunnelSession.fromJson(json as Map<String, dynamic>);
      expect(back.port, 4242);
      expect(back.token, 'abc');
    });

    test('tokens are 32 random bytes, base64url', () {
      final token = TunnelSession.createToken();
      expect(base64Url.decode(token), hasLength(32));
      expect(TunnelSession.createToken(), isNot(token));
    });

    test('flags passed to the elevated process', () {
      expect(tunnelFlag, '--tun');
      expect(sessionFlag, '--session');
    });
  });

  group('TunnelLink framing', () {
    test('sends one JSON object per line', () async {
      final (link, peer) = await _linkPair();
      addTearDown(peer.destroy);
      addTearDown(link.dispose);
      final lines = utf8.decoder.bind(peer).transform(const LineSplitter());
      link.send({'type': 'command', 'id': 1, 'name': 'start'});
      link.send({'type': 'command', 'id': 2, 'name': 'stop'});
      final received = await lines.take(2).toList();
      expect(received, [
        '{"type":"command","id":1,"name":"start"}',
        '{"type":"command","id":2,"name":"stop"}',
      ]);
    });

    test('reads objects split across and packed into packets', () async {
      final (link, peer) = await _linkPair();
      addTearDown(link.dispose);
      final messages = <Map<String, dynamic>>[];
      final done = Completer<void>();
      link.messages.listen(messages.add, onDone: done.complete);

      peer.write('{"type":"reply","id"');
      await peer.flush();
      peer.write(':1,"ok":true}\n\n{"type":"event","name":"log"}\n');
      // Blank lines, non-JSON and non-objects are skipped.
      peer.write('not json\n[1,2]\n"text"\n{"type":"event","name":"x"}\n');
      await peer.flush();
      await peer.close();
      await done.future.timeout(const Duration(seconds: 5));

      expect(messages, [
        {'type': 'reply', 'id': 1, 'ok': true},
        {'type': 'event', 'name': 'log'},
        {'type': 'event', 'name': 'x'},
      ]);
    });

    test('dispose closes the message stream and the socket', () async {
      final (link, peer) = await _linkPair();
      final closed = Completer<void>();
      link.messages.listen(null, onDone: closed.complete);
      final peerDone = peer.drain<void>().catchError((_) {});
      await link.dispose();
      await closed.future.timeout(const Duration(seconds: 5));
      await peerDone.timeout(const Duration(seconds: 5));
      link.send({'after': 'dispose'}); // must not throw
    });
  });

  group('DesktopTunnel where there is no elevated tunnel', () {
    final tunnel = DesktopTunnel.instance;
    // On Linux and Windows prepare() would launch an elevated process.
    final skip = tunnel.isSupported ? 'needs a platform without one' : false;

    test('is only supported on Linux and Windows', () {
      expect(tunnel.isSupported, Platform.isLinux || Platform.isWindows);
    });

    test('prepare and start fail with a reason', () async {
      expect(await tunnel.prepare(), isFalse);
      expect(tunnel.lastError, 'elevation is not available on this platform');
      final started = await tunnel.start(mode: 'm', rules: 'r', apps: 'a');
      expect(started, isFalse);
      expect(tunnel.isConnected, isFalse);
      expect(tunnel.isTunnelUp, isFalse);
    }, skip: skip);

    test('stop and dispose without a link do nothing', () async {
      await tunnel.stop();
      await tunnel.dispose();
      expect(tunnel.isTunnelUp, isFalse);
      expect(tunnel.isConnected, isFalse);
    }, skip: skip);
  });
}
