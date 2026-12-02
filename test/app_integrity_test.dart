import 'package:defyx_vpn/shared/services/app_integrity.dart';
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
    expect(await checkWith(['4C:0E:E8']), isFalse);
  });

  test('unknown signers count as ours', () async {
    expect(await checkWith(const []), isTrue);
  });

  test('without official keys the check is off', () async {
    expect(await checkWith(['4C:0E:E8'], official: const {}), isTrue);
  });
}
