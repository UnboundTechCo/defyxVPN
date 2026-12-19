// Golden: PrivacyNoticeDialog as most users see it and with the EU opt-in,
// on a phone and a TV. Pins its look before it is split into sections.
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice_dialog.dart';
import 'package:defyx_vpn/core/telemetry/consent/consent_region.dart';
import 'package:defyx_vpn/core/telemetry/consent/telemetry_consent.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'golden_harness.dart';

void main() {
  tearDown(() => ConsentRegion.requiresOptIn = false);

  for (final device in GoldenDevice.values) {
    for (final (name, optIn, mentionVpn) in [
      ('default', false, true),
      ('eu_opt_in', true, true),
      ('returning_user', false, false),
    ]) {
      testWidgets('$name on ${device.name}', (tester) async {
        SharedPreferences.setMockInitialValues({});
        ConsentRegion.requiresOptIn = optIn;
        await TelemetryConsent.load(await SharedPreferences.getInstance());
        await pumpGolden(
          tester,
          PrivacyNoticeDialog(
            onAccept: () async => true,
            mentionVpnProfile: mentionVpn,
          ),
          device: device,
        );
        await tester.pumpAndSettle();
        await loadAssets(tester);
        await expectLater(
          find.byType(PrivacyNoticeDialog),
          matchesGoldenFile(goldenFile('privacy_notice_$name', device)),
        );
      }, skip: goldenSkip != false);
    }
  }
}
