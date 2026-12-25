/// What a sign-in request adds to its body to get refresh tokens.
const Map<String, String> refreshTokenMode = {'token_mode': 'refresh'};

/// The tokens a sign-in or a refresh gives. In refresh mode [accessToken]
/// lasts [expiresIn] seconds and [refreshToken] gets new ones; without it
/// (an older server or core) [accessToken] lasts long and is all there is.
class SignInTokens {
  final String accessToken;
  final String? refreshToken;
  final int? expiresIn;

  const SignInTokens(this.accessToken, {this.refreshToken, this.expiresIn});

  /// From a sign-in's JSON answer: an empty [accessToken] when it has none.
  factory SignInTokens.fromJson(Map<String, dynamic> json) {
    final access = json['access_token'];
    final refresh = json['refresh_token'];
    final expiresIn = json['expires_in'];
    return SignInTokens(
      access is String ? access : '',
      refreshToken: refresh is String && refresh.isNotEmpty ? refresh : null,
      expiresIn: expiresIn is int && expiresIn > 0 ? expiresIn : null,
    );
  }
}
