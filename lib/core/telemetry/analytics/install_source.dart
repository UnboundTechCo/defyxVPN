/// What put this Android install on the device, for UsageCount: the build type
/// can't say, since a copy of our Google Play build keeps it wherever it is
/// shared.
///
/// Only these few names go out, never the installer's package name, which
/// could be rare enough to single someone out. The server knows them too
/// (market-backend, app-installer.ts); it counts a new one as `other`.
abstract final class InstallSource {
  static const other = 'other';

  /// Android doesn't know, as for an APK opened on some older versions.
  static const unknown = 'unknown';

  /// An APK someone opened, from a website or a chat, or put on with adb.
  static const file = 'file';

  static const _stores = {
    'com.android.vending': 'googlePlay',
    'com.farsitel.bazaar': 'cafeBazaar',
    'ir.mservices.market': 'myket',
    'com.sec.android.app.samsungapps': 'galaxyStore',
    'com.huawei.appmarket': 'appGallery',
    'com.xiaomi.mipicks': 'getApps',
    'com.xiaomi.market': 'getApps',
  };

  /// Every maker has its own, such as com.miui.packageinstaller.
  static const _packageInstaller = '.packageinstaller';
  static const _adb = 'com.android.shell';

  /// The name for [installer], the package that installed the app
  /// (PackageInfo.installerStore).
  static String of(String? installer) {
    if (installer == null || installer.isEmpty) return unknown;
    if (installer.endsWith(_packageInstaller) || installer == _adb) return file;
    return _stores[installer] ?? other;
  }
}
