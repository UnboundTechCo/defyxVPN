import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_channel.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_link.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_output_log.dart';
import 'package:defyx_vpn/features/vpn/data/desktop/tunnel/tunnel_process_watch.dart';
import 'package:flutter_test/flutter_test.dart';

const Duration _wait = Duration(seconds: 5);

/// Connects to [session] as the tunnel process would and returns the lines
/// the app sends.
Future<(Socket, Stream<Map<String, dynamic>>)> _peer(
  TunnelSession session,
) async {
  final socket = await Socket.connect(
    InternetAddress.loopbackIPv4,
    session.port,
  );
  final lines = utf8.decoder
      .bind(socket)
      .transform(const LineSplitter())
      .map((line) => jsonDecode(line) as Map<String, dynamic>)
      .asBroadcastStream();
  return (socket, lines);
}

void _write(Socket socket, Map<String, dynamic> message) =>
    socket.write('${jsonEncode(message)}\n');

void main() {
  group('message helpers', () {
    test('tunnelExitError adds the output when there is some', () {
      expect(
        tunnelExitError(3, '  \n'),
        'the tunnel process exited with code 3',
      );
      expect(
        tunnelExitError(1, ' boom \n'),
        'the tunnel process exited with code 1: boom',
      );
    });

    test('isTunnelHello needs the type and the token', () {
      expect(isTunnelHello({'type': 'hello', 'token': 't'}, 't'), isTrue);
      expect(isTunnelHello({'type': 'hello', 'token': 'x'}, 't'), isFalse);
      expect(isTunnelHello({'type': 'event', 'token': 't'}, 't'), isFalse);
    });

    test('tunnelLogText keeps non-blank log events only', () {
      expect(tunnelLogText({'name': 'log', 'message': ' hi '}), 'hi');
      expect(tunnelLogText({'name': 'log', 'message': '  '}), isNull);
      expect(tunnelLogText({'name': 'tunnelStopped'}), isNull);
    });

    test('goPanicStart finds a panic or fatal error at a line start', () {
      expect(goPanicStart('a\npanic: x\n'), 2);
      expect(goPanicStart('fatal error: y'), 0);
      expect(goPanicStart('no panic: here'), -1);
    });
  });

  test('TunnelOutputLog keeps the last lines only', () {
    final log = TunnelOutputLog(maxLines: 3);
    log.remember('a\nb');
    log.remember('c\nd');
    expect(log.text, 'b\nc\nd');
  });

  group('TunnelChannel', () {
    late TunnelChannel channel;
    late List<Map<String, dynamic>> messages;
    late int drops;

    setUp(() {
      messages = [];
      drops = 0;
      channel = TunnelChannel(
        onMessage: messages.add,
        onDropped: () => drops++,
      );
    });

    tearDown(() => channel.close());

    test('requests fail while nothing is connected', () {
      expect(channel.isConnected, isFalse);
      expect(channel.request('stop'), throwsStateError);
    });

    test('a wrong token is turned away', () async {
      final session = await channel.open();
      final handshake = Completer<bool>();
      channel.accept(handshake);
      final (socket, lines) = await _peer(session);
      addTearDown(socket.destroy);
      _write(socket, {'type': 'hello', 'token': 'wrong'});
      await lines.drain<void>().timeout(_wait);
      expect(handshake.isCompleted, isFalse);
      expect(channel.isConnected, isFalse);
    });

    test('carries commands, replies and events, then fails on drop', () async {
      final session = await channel.open();
      final handshake = Completer<bool>();
      channel.accept(handshake);
      final (socket, lines) = await _peer(session);
      _write(socket, {'type': 'hello', 'token': session.token});
      expect(await handshake.future.timeout(_wait), isTrue);
      expect(channel.isConnected, isTrue);

      final sent = lines.first;
      final reply = channel.request('start', {'mode': 'm'});
      final command = await sent.timeout(_wait);
      expect(command, {
        'type': 'command',
        'id': 1,
        'name': 'start',
        'mode': 'm',
      });
      _write(socket, {'type': 'event', 'name': 'log', 'message': 'x'});
      _write(socket, {'type': 'reply', 'id': 1, 'ok': true});
      expect(await reply.timeout(_wait), containsPair('ok', true));
      expect(messages, [
        {'type': 'event', 'name': 'log', 'message': 'x'},
      ]);

      final pending = channel.request('stop');
      await socket.close();
      await expectLater(pending, throwsStateError);
      expect(drops, 1);
      expect(channel.isConnected, isFalse);
    });
  });
}
