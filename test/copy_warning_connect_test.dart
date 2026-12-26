// A connection that came up counts as a day of use of a repackaged copy,
// which its warning waits for (CopyWarning).
import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/vpn_updates_rig.dart';

void main() {
  final rig = VpnUpdatesRig.install();
  tearDown(AppIntegrity.reset);

  Future<int?> daysAfterConnecting({required String signer}) async {
    await AppIntegrity.check(
      official: const {'OURS'},
      signers: () async => [signer],
    );
    await rig.startConnecting();
    rig.core.success('Data: VPN connected');
    await rig.settle();
    expect(rig.status(), ConnectionStatus.connected);
    return (await SharedPreferences.getInstance()).getInt('copy_warning_days');
  }

  test('not in our own builds', () async {
    expect(await daysAfterConnecting(signer: 'OURS'), isNull);
  });

  test('in a copy', () async {
    expect(await daysAfterConnecting(signer: 'THEIRS'), 1);
  });
}
