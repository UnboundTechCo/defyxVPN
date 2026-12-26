import 'dart:convert';

import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/vpn_harness.dart';

/// Signs the install with [signer], where only "OURS" is one of our keys.
Future<void> _signedBy(String signer) =>
    AppIntegrity.check(official: const {'OURS'}, signers: () async => [signer]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late VpnHarness h;

  setUpAll(() async => h = await VpnHarness.start());
  setUp(() {
    h.reset();
    h.answers['connect'] = true;
    h.answers['grantVpnPermission'] = true;
  });
  tearDown(() {
    AppIntegrity.reset();
    h.storage.values.remove(apiVersionParametersKey);
  });

  Future<bool> connects() async {
    await h.run(() => h.vpn.handleConnectionButton(h.ref));
    return h.methods.contains('startVPN');
  }

  /// What the flowline said about this install's key (FlowlineSaver).
  void keyIsBlocked(bool blocked) => h.storage.values[apiVersionParametersKey] =
      jsonEncode({copyBlockedField: blocked});

  test('a copy signed by someone else connects', () async {
    await _signedBy('THEIRS');
    expect(await connects(), isTrue);
  });

  test('not once the flowline blocks its key', () async {
    await _signedBy('THEIRS');
    keyIsBlocked(true);
    expect(await connects(), isFalse);
    expect(h.status, ConnectionStatus.disconnected);
  });

  test('and again once the block is lifted', () async {
    await _signedBy('THEIRS');
    keyIsBlocked(false);
    expect(await connects(), isTrue);
  });

  test('our own build connects, even if its key were blocked', () async {
    await _signedBy('OURS');
    keyIsBlocked(true);
    expect(await connects(), isTrue);
  });

  test('an install whose signer is unknown connects', () async {
    await AppIntegrity.check(
      official: const {'OURS'},
      signers: () async => const [],
    );
    keyIsBlocked(true);
    expect(await connects(), isTrue);
  });

  test('nobody is stopped while our keys are not listed', () async {
    await AppIntegrity.check(
      official: const {},
      signers: () async => const ['THEIRS'],
    );
    keyIsBlocked(true);
    expect(await connects(), isTrue);
  });
}
