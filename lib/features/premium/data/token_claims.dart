import 'dart:convert';

/// The payload of a JWT, without checking its signature: it only decides what
/// to display, and the backend verifies the token on every request.
Map<String, dynamic>? tokenClaims(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return null;

  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final claims = jsonDecode(payload);
    return claims is Map<String, dynamic> ? claims : null;
  } catch (_) {
    return null;
  }
}
