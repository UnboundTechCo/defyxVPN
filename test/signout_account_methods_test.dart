import 'package:defyx_vpn/features/connection_methods/application/account_methods_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/flowline_rig.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final methods = [
    builtInMethod,
    flowlineMethod('Tagged built-in', {'kind': 'builtin'}),
    premiumMethod,
    marketMethod,
    flowlineMethod('Invite reward', {'kind': 'invite_bounce'}),
    flowlineMethod('Old premium', {'isPremium': true}),
    flowlineMethod('Old market', {'isMarket': true}),
  ];
  List<Object?> labels(List<dynamic> methods) => [
    for (final method in methods) (method as Map)['label'],
  ];

  test('withoutAccountMethods keeps only built-in methods', () {
    expect(labels(withoutAccountMethods(methods)), [
      'Built-in',
      'Tagged built-in',
    ]);
  });

  test('accountMethodsOf keeps the others', () {
    expect(labels(accountMethodsOf(methods)), [
      'Gold DE',
      'Market NL',
      'Invite reward',
      'Old premium',
      'Old market',
    ]);
  });

  group('signing out', () {
    test('drops the account methods right away, offline too', () async {
      final rig = await FlowlineRig.start(signedIn: true);

      await rig.signOut();

      expect(rig.savedLabels, ['Built-in']);
    });

    test('keeps the methods while signed in', () async {
      final rig = await FlowlineRig.start(signedIn: true);

      await rig.service.dropAccountMethods();

      expect(rig.savedLabels, ['Gold DE', 'Market NL', 'Built-in']);
    });

    test('the cached flowline loaded at startup brings none back', () async {
      final rig = await FlowlineRig.start(saved: [builtInMethod]);
      rig.cached = flowlinePayload([premiumMethod, builtInMethod]);

      await rig.restart();

      expect(rig.savedLabels, ['Built-in']);
    });
  });
}
