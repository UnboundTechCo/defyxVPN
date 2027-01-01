// The app as VoiceOver and TalkBack read it: a walk through its pages, where
// every control needs a name and must work when pressed.
import 'package:defyx_vpn/app/router/app_screen_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/connection_button.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_fonts.dart';
import 'helpers/screen_reader.dart';
import 'helpers/sorted_methods.dart';
import 'helpers/whole_app.dart';

const _connecting = [
  'VPN connecting',
  'Config Numbers: 8',
  'Config label: Gold DE',
  'Config index: 1',
  'VPN item starting',
];

/// The nav bar on the home screen.
const _tabs = [
  'VPN [button, selected, press]',
  'Settings [button, press]',
  'Insights [button, press]',
  'Speed Test [button, press]',
  'Premium [button, press]',
];

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a blind user can connect and use every page', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    final connect = find.byType(ConnectionButton);

    void expectUsable(String page) {
      expect(readScreen(tester), isNotEmpty, reason: page);
      expect(namelessControls(tester), isEmpty, reason: page);
      expect(deadButtons(tester), isEmpty, reason: page);
      expect(blurredButtons(tester), isEmpty, reason: page);
    }

    final app = await WholeApp.open(tester, methods: sortedMethodsFlowline);
    expectUsable('privacy notice');
    await app.tap(find.text(l10n.gotIt));

    // Not connected: the state first, then the button that changes it.
    expect(readScreen(tester).take(2), [
      'Defyx: Disconnected [heading, live]',
      'Connect | Disconnected [button, press]',
    ]);
    expect(readScreen(tester), containsAllInOrder(_tabs));
    expectUsable('home');

    press(tester, 'Connect');
    await app.wait(const Duration(seconds: 1));
    await app.core(_connecting);
    expect(readScreen(tester).take(3), [
      'Defyx: Connecting [heading, live]',
      'Config 1 of 8, CONNECTING VIA GOLD DE []',
      'Stop connecting | Connecting [button, press]',
    ]);
    expectUsable('connecting');

    await app.core(['VPN connected']);
    await app.wait(const Duration(seconds: 2));
    expect(readScreen(tester).take(5), [
      'Defyx: Connected [heading, live]',
      'Location: Netherlands []',
      'Ping: 85 milliseconds | Measures it again [button, press]',
      'Disconnect | Connected [button, press]',
      startsWith('Connected for 0 minutes'),
    ]);
    expectUsable('connected');

    press(tester, l10n.quickMenu);
    await app.wait(const Duration(seconds: 1));
    expect(readScreen(tester), contains('Telegram [button, press]'));
    expectUsable('quick menu');
    press(tester, l10n.close);
    await app.wait(const Duration(seconds: 1));

    press(tester, l10n.assistantTitle);
    await app.wait(const Duration(seconds: 1));
    expectUsable('assistant');
    press(tester, l10n.close);
    await app.wait(const Duration(seconds: 1));

    await app.openTab(AppScreen.settings);
    expect(readScreen(tester).first, startsWith('Settings. '));
    await app.tap(find.text('GOLD'));
    expectUsable('settings');

    for (final (title, page) in [
      (l10n.language, 'languages'),
      (l10n.settingsHealthChecks, 'health checks'),
      (l10n.settingsPrivacy, 'privacy'),
      (l10n.appLogs, 'logs'),
    ]) {
      await tester.ensureVisible(find.text(title.toUpperCase()));
      await tester.pump();
      press(tester, title.toUpperCase());
      await app.wait(const Duration(seconds: 1));
      expectUsable(page);
      await tester.binding.handlePopRoute();
      await app.wait(const Duration(seconds: 1));
    }

    await app.tap(find.text(l10n.settingsSplitTunnel));
    expect(readScreen(tester), contains('OFF [checked, press]'));
    expectUsable('split tunnel');
    press(tester, l10n.back);
    await app.wait(const Duration(seconds: 1));

    await app.openTab(AppScreen.insights);
    expectUsable('insights');
    await app.openTab(AppScreen.speedTest);
    expectUsable('speed test');

    // Ends the connection, whose clock would outlive the test.
    await app.openTab(AppScreen.home);
    await app.tap(connect);

    await app.openTab(AppScreen.premium);
    expectUsable('premium');
    press(tester, l10n.close);
    await app.wait(const Duration(seconds: 1));
    expect(readScreen(tester), contains(_tabs.first));
  });
}
