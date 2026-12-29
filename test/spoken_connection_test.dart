// What VoiceOver and TalkBack say about the connection, in place of the
// headline's joke ("is chilling", "powered up").
import 'package:defyx_vpn/features/home/presentation/spoken_connection.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));

  test('the state and what the shield does, in plain words', () {
    final spoken = {
      for (final status in ConnectionStatus.values)
        status: (status.spokenState(en), status.spokenAction(en)),
    };
    expect(spoken, {
      ConnectionStatus.disconnected: ('Disconnected', 'Connect'),
      ConnectionStatus.loading: ('Connecting', 'Stop connecting'),
      ConnectionStatus.analyzing: ('Connecting', 'Stop connecting'),
      ConnectionStatus.connected: ('Connected', 'Disconnect'),
      ConnectionStatus.disconnecting: ('Disconnecting', 'Disconnect'),
      ConnectionStatus.error: ('Connection failed', 'Connect'),
      ConnectionStatus.noInternet: (
        'No internet. Check your Wi-Fi or mobile data.',
        'Connect',
      ),
      ConnectionStatus.coreDown: ("The VPN isn't working", 'Connect'),
    });
  });

  test('no language mixes up connected and not connected', () {
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = lookupAppLocalizations(locale);
      final states = {
        for (final status in [
          ConnectionStatus.disconnected,
          ConnectionStatus.analyzing,
          ConnectionStatus.connected,
          ConnectionStatus.disconnecting,
          ConnectionStatus.error,
        ])
          status.spokenState(l10n),
      };
      expect(states, hasLength(5), reason: '$locale');
    }
  });
}
