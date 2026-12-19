import 'dart:convert';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';

/// The token in the core's login answer: plain text from older cores, JSON
/// (`access_token`, or `error`, which is thrown) from newer ones.
String coreLoginToken(String? raw) {
  final text = raw?.trim() ?? '';
  if (!text.startsWith('{')) return text;

  final result = _decodeObject(text);
  final error = result['error'];
  if (error is String && error.trim().isNotEmpty) {
    throw ApiException(error.trim());
  }
  final token = result['access_token'];
  return token is String ? token : '';
}

Map<String, dynamic> _decodeObject(String text) {
  try {
    final decoded = jsonDecode(text);
    return decoded is Map<String, dynamic> ? decoded : const {};
  } on FormatException {
    return const {};
  }
}
