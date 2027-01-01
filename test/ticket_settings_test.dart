import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/support/application/ticket_settings_provider.dart';
import 'package:defyx_vpn/features/support/domain/ticket_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/method_sections_fixtures.dart';

// What a support ticket says about the app's settings: enough to help,
// nothing about the person.

SettingsItem _method(
  String title, {
  String kind = 'builtin',
  String? country,
  String? seller,
}) => SettingsItem(
  id: title,
  title: title,
  isEnabled: true,
  isAccessible: true,
  kind: kind,
  country: country,
  seller: seller,
);

String _text({
  SplitTunnelConfig splitTunnel = const SplitTunnelConfig(),
  List<SettingsItem> tried = const [],
  List<SettingsItem> builtIn = const [],
  bool importedMethods = false,
}) => ticketSettingsText(
  language: 'fa',
  killSwitch: true,
  deepScan: false,
  splitTunnel: splitTunnel,
  tried: tried,
  builtIn: builtIn,
  importedMethods: importedMethods,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('tells every setting, one a line', () {
    final one = _method('One');
    final two = _method('Two');
    expect(
      _text(tried: [two], builtIn: [one, two]),
      'Kill switch: on\n'
      'Deep scan: off\n'
      'Split tunnel: off\n'
      'Methods on, in order: Two\n'
      'Built-in methods off: One\n'
      'Language: fa',
    );
  });

  test('names no app, website or address of split tunneling', () {
    final text = _text(
      splitTunnel: const SplitTunnelConfig(
        mode: SplitTunnelMode.excludeSelected,
        apps: ['com.secret.bank'],
        rules: [
          SplitTunnelRule(
            type: SplitTunnelRuleType.domain,
            value: 'private.example',
          ),
        ],
        geoSite: 'ir',
      ),
    );
    expect(
      text,
      contains(
        'Split tunnel: skipping the VPN: 1 app, 1 website, and sites of IR',
      ),
    );
    expect(text, isNot(contains('secret')));
    expect(text, isNot(contains('private')));
  });

  test('names other methods by kind and country only', () {
    final text = _text(
      tried: [
        _method('My plan 1', kind: 'premium', country: 'de'),
        _method('My plan 2', kind: 'premium', country: 'de'),
        _method('Fast one', kind: 'market', seller: 'Sara'),
        _method('From a friend', kind: 'gift'),
      ],
    );
    expect(text, contains('in order: Premium DE ×2, Market, Reward\n'));
    expect(text, isNot(contains('Sara')));
  });

  test("an imported config's own title stays on the device", () {
    final text = _text(
      tried: [
        _method("Sara's server", kind: 'market'),
        _method('Work'),
      ],
      importedMethods: true,
    );
    expect(text, contains('Methods on, in order: Market, Work\n'));
    expect(text, contains('Some methods come from an imported file'));
    expect(text, isNot(contains('Sara')));
  });

  test('reads what the app has saved', () async {
    SharedPreferences.setMockInitialValues({
      'language_auto_detect': false,
      'selected_language': 'fa',
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = FakeSecureStorage()
      ..values['split_tunnel_v1'] = '{"mode":"onlySelected","apps":["a.b"]}';
    final (container, notifier) = await startSettingsNotifier(
      storage,
      flowline: [],
      overrides: [languageProvider.overrideWith(() => LanguageNotifier(prefs))],
    );
    notifier.toggleSetting(
      SettingsGroupId.trafficControl,
      SettingsItemId.killSwitch,
    );
    expect(
      await container.read(ticketSettingsProvider)(),
      'Kill switch: on\n'
      'Deep scan: off\n'
      'Split tunnel: using the VPN, only: 1 app\n'
      'Language: fa',
    );
  });

  test('settings that cannot be read hold no ticket back', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        languageProvider.overrideWith(() => LanguageNotifier(prefs)),
        secureStorageProvider.overrideWith((_) => throw StateError('locked')),
      ],
    );
    addTearDown(container.dispose);
    expect(await container.read(ticketSettingsProvider)(), isNull);
  });
}
