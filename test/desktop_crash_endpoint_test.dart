import 'package:defyx_vpn/shared/services/desktop_crash_endpoint.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('desktop crashes only target a Firebase HTTPS function', () {
    expect(
      desktopCrashEndpoint(' defyx-example '),
      Uri.parse(
        'https://europe-west3-defyx-example.cloudfunctions.net/desktopCrash',
      ),
    );
    expect(desktopCrashEndpoint(null), isNull);
    expect(desktopCrashEndpoint(''), isNull);
    expect(desktopCrashEndpoint('https://example.com'), isNull);
    expect(desktopCrashEndpoint('defyx-example/path'), isNull);
  });
}
