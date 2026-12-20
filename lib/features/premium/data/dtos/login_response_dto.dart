import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'login_response_dto.freezed.dart';
part 'login_response_dto.g.dart';

/// A sign-in's answer. [refreshToken] and [expiresIn] come only in refresh
/// mode, which the sign-in asks for.
@freezed
abstract class LoginResponse with _$LoginResponse {
  const LoginResponse._();

  const factory LoginResponse({
    @JsonKey(name: 'access_token') required String accessToken,
    @JsonKey(name: 'refresh_token', includeIfNull: false) String? refreshToken,
    @JsonKey(name: 'expires_in', includeIfNull: false) int? expiresIn,
  }) = _LoginResponse;

  SignInTokens get tokens => SignInTokens(
    accessToken,
    refreshToken: refreshToken,
    expiresIn: expiresIn,
  );

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);
}
