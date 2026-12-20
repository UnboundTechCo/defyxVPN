/// Where the premium API's requests get their access token.
abstract interface class AccessTokenSource {
  /// The access token to send now; empty when signed out.
  Future<String> accessToken();

  /// A new access token after the server refused the one sent; null when none
  /// can be had.
  Future<String?> refreshNow();
}
