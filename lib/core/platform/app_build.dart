import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

// Android's version code isn't the build number: the TV bundle and the APKs
// per processor add to it (AppBuildChannel.kt).
const _androidBuild = MethodChannel('com.defyx.app_build');

/// The app's build number, the same on every platform: 385 for
/// `6.9.2+385`. Null when it can't be read.
Future<int?> readAppBuild({bool? isAndroid}) async {
  try {
    if (isAndroid ?? Platform.isAndroid) {
      return await _androidBuild.invokeMethod<int>('number');
    }
    return int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
  } catch (e) {
    AppLog.error('Could not read the build number: $e');
    return null;
  }
}

final appBuildProvider = FutureProvider<int?>((ref) => readAppBuild());
