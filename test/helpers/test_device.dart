import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
// ignore: depend_on_referenced_packages
import 'package:device_info_plus_platform_interface/device_info_plus_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gives the computer the tests run on, a Mac or a Linux one, the device ID
/// [id], which guest accounts are tied to. Null: it has none.
void useDeviceId(String? id) {
  final before = DeviceInfoPlatform.instance;
  addTearDown(() => DeviceInfoPlatform.instance = before);
  DeviceInfoPlatform.instance = _TestDevice(id);
}

class _TestDevice extends DeviceInfoPlatform {
  _TestDevice(this.id);

  final String? id;

  @override
  Future<BaseDeviceInfo> deviceInfo() async => Platform.isLinux
      ? LinuxDeviceInfo(
          name: 'Test',
          id: 'test',
          prettyName: 'Test computer',
          machineId: id,
        )
      : BaseDeviceInfo({
          for (final text in [
            ...['computerName', 'hostName', 'arch', 'model', 'modelName'],
            ...['kernelVersion', 'osRelease'],
          ])
            text: 'Test',
          for (final number in [
            ...['majorVersion', 'minorVersion', 'patchVersion'],
            ...['activeCPUs', 'memorySize', 'cpuFrequency'],
          ])
            number: 1,
          'systemGUID': id,
        });
}
