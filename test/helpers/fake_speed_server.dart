// Local stand-ins for the speed test: a fake Cloudflare server, a counting
// HTTP proxy and a port nobody listens on.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

/// Minimal stand-in for speed.cloudflare.com.
class FakeSpeedServer {
  late final HttpServer _server;
  final List<String> requests = [];

  /// The size of every download asked for and of every upload received.
  final List<int> downloads = [];
  final List<int> uploads = [];

  /// Status codes to answer with before serving normally.
  final List<int> failNext = [];

  /// When set, downloads send only this share of the requested bytes.
  double bodyShare = 1;

  /// When set, downloads trickle out slowly (for cancellation tests).
  bool slow = false;

  /// How many of the next slow downloads break off, and after how long.
  int breaks = 0;
  Duration breakAfter = const Duration(milliseconds: 100);

  /// How long the server takes to answer an upload it has received.
  Duration uploadAnswerDelay = Duration.zero;

  /// Slow downloads that somebody still receives.
  int _receiving = 0;

  /// Ends once nobody receives a slow download any more; fails after a second.
  Future<void> idle() async {
    for (var i = 0; _receiving > 0 && i < 50; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(_receiving, 0, reason: 'downloads that go on after the end');
  }

  String get baseUrl => 'http://127.0.0.1:${_server.port}';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handle);
  }

  Future<void> close() => _server.close(force: true);

  Future<void> _handle(HttpRequest request) async {
    requests.add('${request.method} ${request.uri.path}');
    final response = request.response;

    if (failNext.isNotEmpty) {
      await request.drain<void>();
      response.statusCode = failNext.removeAt(0);
      response.headers.set(HttpHeaders.retryAfterHeader, '0');
      response.write('error');
      await response.close();
      return;
    }

    response.headers.set('server-timing', 'cfRequestDuration;dur=2');
    if (request.uri.path == '/__down') {
      final requested = int.parse(request.uri.queryParameters['bytes']!);
      if (requested > 0) downloads.add(requested);
      final bytes = (requested * bodyShare).round();
      response.contentLength = bytes;
      if (slow && bytes > 0) return _trickle(response, bytes);
      response.add(Uint8List(bytes));
      await response.close();
    } else if (request.uri.path == '/__up') {
      final received = await request.fold<int>(0, (n, c) => n + c.length);
      uploads.add(received);
      await Future<void>.delayed(uploadAnswerDelay);
      response.write('$received');
      await response.close();
    } else {
      response.statusCode = 404;
      await response.close();
    }
  }

  /// Sends [bytes] in small chunks with pauses, until the client hangs up. It
  /// breaks off on the way if this is one of the [breaks].
  Future<void> _trickle(HttpResponse response, int bytes) async {
    final breaksOff = breaks > 0;
    if (breaksOff) breaks--;
    final clock = Stopwatch()..start();
    final socket = await response.detachSocket();
    _receiving++;
    var isOpen = true;
    socket.listen((_) {}, onError: (_) {}, onDone: () => isOpen = false);
    socket.done.ignore();
    for (var sent = 0; isOpen && sent < bytes; sent += 1000) {
      if (breaksOff && clock.elapsed >= breakAfter) break;
      socket.add(Uint8List(1000));
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    socket.destroy();
    _receiving--;
  }
}

/// Forward HTTP proxy that counts what goes through it, like the VPN core's
/// local inbound.
class CountingProxy {
  late final HttpServer _server;
  final HttpClient _upstream = HttpClient();
  int forwarded = 0;

  int get port => _server.port;

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      forwarded++;
      final upstream = await _upstream.openUrl(request.method, request.uri);
      await upstream.addStream(request);
      final reply = await upstream.close();
      request.response.statusCode = reply.statusCode;
      reply.headers.forEach((name, values) {
        if (name != HttpHeaders.transferEncodingHeader) {
          request.response.headers.set(name, values);
        }
      });
      await request.response.addStream(reply);
      await request.response.close();
    });
  }

  Future<void> close() async {
    _upstream.close(force: true);
    await _server.close(force: true);
  }
}

Future<int> closedPort() async {
  final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final port = socket.port;
  await socket.close();
  return port;
}
