import 'dart:convert';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';

/// The tokens in the core's login answer: a bare token from older cores, JSON
/// (`access_token` with, in refresh mode, `refresh_token` and `expires_in`;
/// or `error`, some with a `code`, which is thrown) from newer ones.
SignInTokens coreLoginTokens(String? raw) {
  final text = raw?.trim() ?? '';
  if (!text.startsWith('{')) return SignInTokens(text);

  final result = _decodeObject(text);
  final error = result['error'];
  if (error is String && error.trim().isNotEmpty) {
    final code = result['code'];
    throw ApiException(error.trim(), code: code is String ? code : null);
  }
  return SignInTokens.fromJson(result);
}

Map<String, dynamic> _decodeObject(String text) {
  try {
    final decoded = jsonDecode(text);
    return decoded is Map<String, dynamic> ? decoded : const {};
  } on FormatException {
    return const {};
  }
}
