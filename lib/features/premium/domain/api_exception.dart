import 'package:flutter/services.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  /// The [code] of a login that never reached the server, so nothing was sent.
  static const serverUnreachable = 'SERVER_UNREACHABLE';

  final String message;
  final int? statusCode;

  /// The name of the refusal, e.g. the server's `WAIT_FOR_ANSWER`.
  final String? code;

  @override
  String toString() => message;
}

String errorMessage(Object error, String fallback) {
  final message = switch (error) {
    ApiException(:final message) => message,
    PlatformException(:final message) => message,
    _ => null,
  };
  return message == null || message.trim().isEmpty ? fallback : message.trim();
}

String? serverMessageFrom(Object? body) =>
    body is String ? null : _messageIn(body);

String? _messageIn(Object? value) {
  if (value is String) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }
  if (value is List) {
    final parts = value.map(_messageIn).whereType<String>().toList();
    return parts.isEmpty ? null : parts.join('\n');
  }
  if (value is Map) {
    return _messageIn(value['message']) ??
        _constraintsIn(value['constraints']) ??
        _messageIn(value['children']);
  }
  return null;
}

String? _constraintsIn(Object? value) {
  if (value is! Map) return null;
  final entries = value.entries.toList()
    ..sort((a, b) => '${a.key}'.compareTo('${b.key}'));
  return _messageIn(entries.map((entry) => entry.value).toList());
}
