// Who this device is, for the premium API's device-bound logins: a stable
// id per platform and a readable model name.

import 'dart:convert';
import 'dart:io';

import 'package:android_id/android_id.dart';
import 'package:device_info_plus/device_info_plus.dart';

/// This device as login JSON, with the fields in [plus].
Future<String> describeThisDevice({
  Map<String, String> plus = const {},
}) async => jsonEncode({...await thisDevice(), ...plus});

/// This device's id, OS and name for the backend, each left out if unknown.
Future<Map<String, String>> thisDevice() async {
  final id = await deviceIdOrNull();
  final name = await deviceName();
  return {
    'device_id': ?id,
    'os': Platform.operatingSystem,
    'device_name': ?name,
  };
}

Future<String?> deviceIdOrNull() async {
  try {
    final id = (await deviceId())?.trim() ?? '';
    return id.isEmpty ? null : id;
  } catch (_) {
    return null;
  }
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

Future<String?> deviceId() async {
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

Future<String?> deviceName() async {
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
