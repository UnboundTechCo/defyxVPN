import 'package:defyx_vpn/core/telemetry/analytics/install_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('names the stores a copy could be in', () {
    expect(InstallSource.of('com.android.vending'), 'googlePlay');
    expect(InstallSource.of('com.farsitel.bazaar'), 'cafeBazaar');
    expect(InstallSource.of('ir.mservices.market'), 'myket');
  });

  test("an opened APK is a file, with any maker's package installer", () {
    for (final installer in [
      'com.google.android.packageinstaller',
      'com.android.packageinstaller',
      'com.miui.packageinstaller',
      'com.android.shell',
    ]) {
      expect(InstallSource.of(installer), InstallSource.file);
    }
  });

  test('never passes on the package name of another installer', () {
    expect(InstallSource.of('com.example.rare.store'), InstallSource.other);
    expect(InstallSource.of('com.android.vending.fake'), InstallSource.other);
  });

  test('says so when Android does not know', () {
    expect(InstallSource.of(null), InstallSource.unknown);
    expect(InstallSource.of(''), InstallSource.unknown);
  });
}
