// Golden: the whole MainScreen (header, shield, tips, ad box) for a user who
// has accepted the privacy notice, disconnected and connected, on a phone
// and a TV. Pins its look before main_screen.dart is split.
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/home/presentation/screens/main_screen.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/main_screen_rig.dart';
import 'golden_harness.dart';

void main() {
  // Written for the features this build hides.
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);
  for (final device in GoldenDevice.values) {
    for (final status in [
      ConnectionStatus.disconnected,
      ConnectionStatus.connected,
    ]) {
      testWidgets('${status.name} on ${device.name}', (tester) async {
        await pumpMainScreen(tester, device: device, status: status);
        await loadAssets(tester);
        await tester.pump(const Duration(milliseconds: 500));
        await expectLater(
          find.byType(MainScreen),
          matchesGoldenFile(goldenFile('main_screen_${status.name}', device)),
        );
        await unmountMainScreen(tester);
      }, skip: goldenSkip != false);
    }
  }
}
