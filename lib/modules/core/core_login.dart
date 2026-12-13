import 'dart:convert';

import 'package:defyx_vpn/core/premium/api_exception.dart';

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
