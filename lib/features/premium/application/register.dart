import 'dart:io';

import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/data/device_identity.dart' as device;
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/premium/domain/sign_in_tokens.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class Register {
  final WidgetRef ref;

  Register({required this.ref});
  Future<AuthorizationCredentialAppleID?> _authorizeByApple() async {
    try {
      return await SignInWithApple.getAppleIDCredential(
        scopes: [AppleIDAuthorizationScopes.email],
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  static const _loginFailed = 'Login failed. Please try again.';

  Future<bool> registerByApple() async {
    try {
      final credential = await _authorizeByApple();
      if (credential == null) {
        return false;
      }

      final deviceId = await device.deviceIdOrNull();
      final deviceName = await device.deviceName();
      final premiumApiService = await ref.read(
        premiumApiServiceProvider.future,
      );
      final result = await premiumApiService.loginByApple(
        credential.authorizationCode,
        deviceId: deviceId,
        deviceName: deviceName,
      );
      await ref
          .read(authProvider.notifier)
          .login(credential.email ?? "", result.tokens);
      return true;
    } on SignInWithAppleAuthorizationException catch (error) {
      ToastUtil.showToast(
        error.message.trim().isEmpty ? _loginFailed : error.message,
      );
      return false;
    } catch (error) {
      ToastUtil.showToast(errorMessage(error, _loginFailed));
      return false;
    }
  }

  /// This device as the core's login JSON: id, OS and name, and the ask for
  /// refresh tokens (which an older core leaves out of its request).
  Future<String> describeDevice() =>
      device.describeThisDevice(plus: refreshTokenMode);

  /// Signs in to the guest account tied to this device, creating it on first
  /// use.
  Future<bool> guestModeLogin() async {
    final uniqueIdentifier = await device.deviceId();
    if (uniqueIdentifier == null || uniqueIdentifier.isEmpty) {
      return false;
    }

    final deviceName = await device.deviceName();
    final premiumApiService = await ref.read(premiumApiServiceProvider.future);
    final login = switch (Platform.operatingSystem) {
      'android' => premiumApiService.guestModeLoginAndroid(
        uniqueIdentifier,
        deviceName: deviceName,
      ),
      'windows' => premiumApiService.guestModeLoginWindows(
        uniqueIdentifier,
        deviceName: deviceName,
      ),
      'linux' => premiumApiService.guestModeLoginLinux(
        uniqueIdentifier,
        deviceName: deviceName,
      ),
      _ => premiumApiService.guestModeLoginApple(
        uniqueIdentifier,
        deviceName: deviceName,
      ),
    };
    final result = await login
        .then((result) async {
          final authService = ref.read(authProvider.notifier);

          await authService.login("", result.tokens);
          return true;
        })
        .catchError((Object error) {
          ToastUtil.showToast(errorMessage(error, _loginFailed));
          return false;
        });
    return result;
  }
}
