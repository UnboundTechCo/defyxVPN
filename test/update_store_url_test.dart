import 'package:defyx_vpn/features/app_update/domain/update_store_url.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() {
    dotenv.loadFromString(
      envString: [
        'LINK_APP_STORE=app-store',
        'LINK_TEST_FLIGHT=test-flight',
        'LINK_GITHUB=github',
        'LINK_GOOGLE_PLAY=google-play',
        'LINK_MICROSOFT_STORE=microsoft-store',
      ].join('\n'),
    );
  });

  test('each build type updates from its own store', () {
    expect(updateStoreUrl('testFlight'), 'test-flight');
    expect(updateStoreUrl('appStore'), 'app-store');
    expect(updateStoreUrl('googlePlay'), 'google-play');
    expect(updateStoreUrl('microsoftStore'), 'microsoft-store');
    expect(updateStoreUrl('github'), 'github');
  });

  test('an unknown build type falls back to GitHub', () {
    expect(updateStoreUrl('sideloaded'), 'github');
  });
}
