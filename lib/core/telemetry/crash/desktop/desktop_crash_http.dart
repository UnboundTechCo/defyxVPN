import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_firebase_project.dart';

/// POSTs [body] to [uri] for the crash intake. Never follows redirects, and
/// gives up after [timeout] at each step.
Future<CrashFirebaseResponse> postCrashRequest(
  HttpClient client,
  Uri uri,
  String body,
  ContentType contentType,
  String? token, {
  required Duration timeout,
}) async {
  final request = await client.postUrl(uri).timeout(timeout);
  request.followRedirects = false;
  request.headers.contentType = contentType;
  if (token != null) {
    request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
  }
  request.write(body);
  final response = await request.close().timeout(timeout);
  final raw = await utf8.decoder.bind(response).join().timeout(timeout);
  Map<String, dynamic> responseBody = {};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) responseBody = decoded;
  } on FormatException {
    // Some transient HTTP errors have no JSON response.
  }
  return (status: response.statusCode, body: responseBody);
}
