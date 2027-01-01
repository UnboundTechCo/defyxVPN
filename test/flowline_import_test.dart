// Configs from imported files next to those of the account: none of the two
// may cost the user the other.
import 'dart:async';

import 'package:defyx_vpn/features/connection_methods/application/imported_methods_provider.dart';
import 'package:defyx_vpn/features/connection_methods/domain/flowline_import.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/flowline_rig.dart';

final _bought = flowlineMethod('Bought', {
  'kind': 'market',
  'isMarket': true,
  'planId': '9',
});
final _newBuiltIn = flowlineMethod('New built-in');
final _file = flowlinePayload([_bought, _newBuiltIn]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test("adds the file's config to what the account has", () async {
    final rig = await FlowlineRig.start(signedIn: true);

    expect(await rig.service.importFile(' $_file\n'), FlowlineImport.configs);

    const all = ['Bought', 'Gold DE', 'Market NL', 'New built-in'];
    expect(rig.savedLabels, all);
    expect(rig.container.read(hasImportedMethodsProvider), isTrue);
    final tried = rig.container.read(settingsProvider.notifier).getPattern();
    expect(tried.split(','), unorderedEquals(all));

    await rig.restart();
    expect(rig.savedLabels, all);
  });

  test('works signed out, and an update keeps the config', () async {
    final rig = await FlowlineRig.start(saved: [builtInMethod]);
    await rig.service.importFile(_file);
    expect(rig.savedLabels, ['Bought', 'New built-in']);

    await rig.fetch([builtInMethod]);
    expect(rig.savedLabels, ['Bought', 'Built-in']);
  });

  test('a plan bought or signed in to later shows up at once', () async {
    final rig = await FlowlineRig.start(saved: [builtInMethod]);
    await rig.service.importFile(_file);

    rig.signIn();
    await rig.fetch([premiumMethod, builtInMethod]);

    expect(rig.savedLabels, ['Bought', 'Gold DE', 'Built-in']);
  });

  test('signing out keeps the config and drops the account', () async {
    final rig = await FlowlineRig.start(signedIn: true);
    await rig.service.importFile(_file);

    await rig.signOut();

    expect(rig.savedLabels, ['Bought', 'New built-in']);
  });

  test('a premium config turns Premium on until it is removed', () async {
    final rig = await FlowlineRig.start(saved: [builtInMethod]);
    await rig.service.importFile(flowlinePayload([premiumMethod, _newBuiltIn]));
    expect(rig.container.read(premiumStatusProvider), isTrue);
    expect(rig.container.read(adsAllowedProvider), isFalse);

    await rig.service.removeImported();

    expect(rig.savedLabels, ['New built-in']);
    expect(rig.container.read(premiumStatusProvider), isFalse);
    expect(rig.container.read(hasImportedMethodsProvider), isFalse);
  });

  test('two files one after the other both stay', () async {
    final rig = await FlowlineRig.start(saved: [builtInMethod]);
    await rig.service.importFile(_file);
    await rig.service.importFile(flowlinePayload([marketMethod, _newBuiltIn]));
    expect(rig.savedLabels, ['Bought', 'Market NL', 'New built-in']);
  });

  test('a fetch under way during the import does not lose it', () async {
    final rig = await FlowlineRig.start(saved: [builtInMethod]);
    final asked = Completer<void>();
    final answers = Completer<void>();
    rig.whileFetching = () {
      asked.complete();
      return answers.future;
    };
    final fetch = rig.fetch([builtInMethod]);
    await asked.future;

    final import = rig.service.importFile(_file);
    answers.complete();
    await Future.wait([fetch, import]);

    expect(rig.savedLabels.first, 'Bought');
  });

  test('a file that does not open changes nothing', () async {
    final rig = await FlowlineRig.start(signedIn: true);
    final before = rig.savedLabels;
    for (final file in [FlowlineRig.brokenFile, '{}', 'no json']) {
      expect(await rig.service.importFile(file), FlowlineImport.unreadable);
    }
    expect(rig.savedLabels, before);
  });

  test('says when the file has no config, or only an expired one', () async {
    final rig = await FlowlineRig.start(saved: [builtInMethod]);
    final over = {..._bought, 'expire_at': '2020-01-01T00:00:00Z'};
    for (final methods in [
      [_newBuiltIn],
      [over, _newBuiltIn],
    ]) {
      expect(
        await rig.service.importFile(flowlinePayload(methods)),
        FlowlineImport.noConfigs,
      );
      expect(rig.savedLabels, ['New built-in']);
    }
  });
}
