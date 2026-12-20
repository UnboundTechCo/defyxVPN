import 'dart:convert';
import 'dart:io';

/// A request the [ScriptedServer] got.
typedef SeenRequest = ({String path, String? auth, Map<String, dynamic> body});

/// A local HTTP server that answers each path as [answer] says, and keeps
/// every request it got in [seen].
class ScriptedServer {
  late final HttpServer _server;
  final List<SeenRequest> seen = [];

  /// The status and JSON body for a request; 404 by default.
  (int, Object) Function(SeenRequest request) answer = (_) => (404, const {});

  String get baseUrl => 'http://127.0.0.1:${_server.port}/';

  Iterable<String> get paths => seen.map((request) => request.path);

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      final text = await utf8.decoder.bind(request).join();
      final body = text.isEmpty ? const {} : jsonDecode(text);
      final seenRequest = (
        path: request.uri.path,
        auth: request.headers.value(HttpHeaders.authorizationHeader),
        body: body is Map<String, dynamic> ? body : const <String, dynamic>{},
      );
      seen.add(seenRequest);
      final (status, reply) = answer(seenRequest);
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(reply));
      await request.response.close();
    });
  }

  Future<void> close() => _server.close(force: true);
}
