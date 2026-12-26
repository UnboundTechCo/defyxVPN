import 'package:defyx_vpn/core/security/app_integrity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ours = 'AA:BB:CC';
  tearDown(AppIntegrity.reset);

  Future<bool> checkWith(
    List<String> signers, {
    Set<String> official = const {ours},
  }) async {
    await AppIntegrity.check(official: official, signers: () async => signers);
    return AppIntegrity.isOfficial;
  }

  test('an install signed with one of our keys is ours', () async {
    expect(await checkWith(['aa:bb:cc']), isTrue);
    expect(await checkWith(['11:22', ours]), isTrue); // after a key rotation
  });

  test('an install signed by someone else is not', () async {
    expect(await checkWith(['DE:AD:BE']), isFalse);
  });

  test('the real list has whole fingerprints, one per place we publish', () {
    final fingerprint = RegExp(r'^[0-9A-F]{2}(:[0-9A-F]{2}){31}$');
    expect(AppIntegrity.officialSigners, hasLength(2));
    expect(AppIntegrity.officialSigners, everyElement(matches(fingerprint)));
  });

  test('each real key is ours, and an unknown one is not', () async {
    Future<bool> signedBy(String key) async {
      await AppIntegrity.check(signers: () async => [key]);
      return AppIntegrity.isOfficial;
    }

    for (final key in AppIntegrity.officialSigners) {
      expect(await signedBy(key), isTrue);
    }
    expect(await signedBy(List.filled(32, 'AB').join(':')), isFalse);
  });

  test('unknown signers count as ours', () async {
    expect(await checkWith(const []), isTrue);
  });

  test('names the certificate the install is signed with now', () async {
    final old = List.filled(32, '11').join(':');
    final current = List.filled(32, 'ab').join(':');
    await checkWith([old, current], official: const {});
    expect(AppIntegrity.signer, 'AB' * 32);
  });

  test('names no certificate that is not a SHA-256', () async {
    await checkWith(const ['DE:AD:BE']);
    expect(AppIntegrity.signer, isNull);
    await checkWith(const []);
    expect(AppIntegrity.signer, isNull);
  });

  test('without official keys the check is off', () async {
    expect(await checkWith(['DE:AD:BE'], official: const {}), isTrue);
  });
}
