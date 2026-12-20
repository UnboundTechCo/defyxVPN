import 'package:flutter/foundation.dart' show protected;
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:defyx_vpn/features/vpn/data/core_login.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Calls the flowline and account login through the `com.defyx.vpn` channel.
mixin VpnFlowlineCalls {
  @protected
  MethodChannel get vpnChannel;

  Future<String> getFlowLine(String token) async {
    final isTestMode = dotenv.env['IS_TEST_MODE'] ?? 'false';
    final flowLine = await vpnChannel.invokeMethod<String>('getFlowLine', {
      "isTest": isTestMode,
      "token": token,
    });
    return flowLine ?? '';
  }

  Future<String> getCachedFlowLine() async {
    final info = await vpnChannel.invokeMethod<String>('getCachedFlowLine');
    return info ?? "";
  }

  Future<String> decodeAndVerifyFlowline(String flowLine) async {
    final decoded = await vpnChannel.invokeMethod<String>(
      'decodeAndVerifyFlowline',
      {"flowLine": flowLine},
    );
    return decoded ?? "";
  }

  Future<SignInTokens> login(
    String email,
    String password,
    String device,
  ) async => coreLoginTokens(
    await vpnChannel.invokeMethod<String>('login', {
      "email": email,
      "password": password,
      "device": device,
    }),
  );

  Future<SignInTokens> loginByCode(String code, String device) async =>
      coreLoginTokens(
        await vpnChannel.invokeMethod<String>('loginByCode', {
          "code": code,
          "device": device,
        }),
      );
}
