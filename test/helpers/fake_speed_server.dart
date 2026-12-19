// Local stand-ins for the speed test: a fake Cloudflare server, a counting
// HTTP proxy and a port nobody listens on.
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';

/// Minimal stand-in for speed.cloudflare.com.
class FakeSpeedServer {
  late final HttpServer _server;
  final List<String> requests = [];

  /// Status codes to answer with before serving normally.
  final List<int> failNext = [];

  /// When set, downloads send only this share of the requested bytes.
  double bodyShare = 1;

  /// When set, downloads trickle out slowly (for cancellation tests).
  bool slow = false;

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
      final bytes = (requested * bodyShare).round();
      response.contentLength = bytes;
      if (slow) {
        for (var sent = 0; sent < bytes; sent += 1000) {
          response.add(Uint8List(1000));
          await response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      } else {
        response.add(Uint8List(bytes));
      }
      await response.close();
    } else if (request.uri.path == '/__up') {
      final received = await request.fold<int>(0, (n, c) => n + c.length);
      response.write('$received');
      await response.close();
    } else {
      response.statusCode = 404;
      await response.close();
    }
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
