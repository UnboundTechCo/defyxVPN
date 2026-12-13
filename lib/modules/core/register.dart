import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/premium/api_exception.dart';
import 'package:defyx_vpn/core/premium/api_premium.dart';
import 'package:defyx_vpn/core/utils/toast_util.dart';
import 'package:defyx_vpn/modules/settings/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:android_id/android_id.dart';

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

      final deviceId = await _deviceIdOrNull();
      final deviceName = await getDeviceName();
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
          .login(credential.email ?? "", result.access_token);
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

  Future<String> describeDevice() async {
    final deviceId = await _deviceIdOrNull();
    final deviceName = await getDeviceName();
    return jsonEncode({
      'device_id': ?deviceId,
      'os': Platform.operatingSystem,
      'device_name': ?deviceName,
    });
  }

  Future<String?> _deviceIdOrNull() async {
    try {
      final id = (await getDeviceId())?.trim() ?? '';
      return id.isEmpty ? null : id;
    } catch (_) {
      return null;
    }
  }

  /// Signs in to the guest account tied to this device, creating it on first
  /// use.
  Future<bool> guestModeLogin() async {
    final uniqueIdentifier = await getDeviceId();
    if (uniqueIdentifier == null || uniqueIdentifier.isEmpty) {
      return false;
    }

    final deviceName = await getDeviceName();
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

          await authService.login("", result.access_token);
          return true;
        })
        .catchError((Object error) {
          ToastUtil.showToast(errorMessage(error, _loginFailed));
          return false;
        });
    return result;
  }

  Future<String?> _getIosDeviceId() async {
    final info = await DeviceInfoPlugin().iosInfo;
    return info.identifierForVendor;
  }

  Future<String?> _getMacDeviceId() async {
    final info = await DeviceInfoPlugin().macOsInfo;
    return info.systemGUID;
  }

  Future<String?> _getAndroidDeviceId() async {
    const androidIdPlugin = AndroidId();
    final String? androidId = await androidIdPlugin.getId();
    return androidId;
  }

  Future<String?> _getWindowsDeviceId() async {
    final info = await DeviceInfoPlugin().windowsInfo;
    return info.deviceId;
  }

  Future<String?> _getLinuxDeviceId() async {
    final info = await DeviceInfoPlugin().linuxInfo;
    return info.machineId;
  }

  Future<String?> getDeviceId() async {
    if (Platform.isIOS) {
      return await _getIosDeviceId();
    } else if (Platform.isMacOS) {
      return await _getMacDeviceId();
    } else if (Platform.isAndroid) {
      return await _getAndroidDeviceId();
    } else if (Platform.isWindows) {
      return await _getWindowsDeviceId();
    } else if (Platform.isLinux) {
      return await _getLinuxDeviceId();
    }
    return null;
  }

  Future<String?> getDeviceName() async {
    try {
      final name = (await _readDeviceName())?.trim() ?? '';
      if (name.isEmpty) {
        return null;
      }
      return name.length > 100 ? name.substring(0, 100) : name;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _readDeviceName() async {
    final deviceInfo = DeviceInfoPlugin();
    if (Platform.isIOS) {
      return (await deviceInfo.iosInfo).modelName;
    } else if (Platform.isMacOS) {
      return (await deviceInfo.macOsInfo).modelName;
    } else if (Platform.isAndroid) {
      final info = await deviceInfo.androidInfo;
      return _androidDeviceName(info.manufacturer, info.model);
    } else if (Platform.isWindows) {
      return (await deviceInfo.windowsInfo).productName;
    } else if (Platform.isLinux) {
      return (await deviceInfo.linuxInfo).prettyName;
    }
    return null;
  }

  String _androidDeviceName(String manufacturer, String model) {
    if (manufacturer.isEmpty ||
        model.toLowerCase().startsWith(manufacturer.toLowerCase())) {
      return model;
    }
    return '${manufacturer[0].toUpperCase()}${manufacturer.substring(1)} $model';
  }
}
