// The core's network status: parsed from its message, and shown under the
// header only after a failed connect, when the network is the cause.
import 'package:defyx_vpn/features/home/presentation/widgets/header/network_status_note.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/core_network_status.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _Connection extends ConnectionStateNotifier {
  _Connection(this.status);
  final ConnectionStatus status;
  @override
  ConnectionState build() => ConnectionState(status: status);
}

Future<void> _pump(
  WidgetTester tester,
  ConnectionStatus status,
  CoreNetworkStatus network,
) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      connectionStateProvider.overrideWith(() => _Connection(status)),
      coreNetworkStatusProvider.overrideWith((ref) => network),
    ],
    child: ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (_, _) => const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: NetworkStatusNote()),
      ),
    ),
  ),
);

void main() {
  test('reads the status from the core message, and nothing else', () {
    expect(
      CoreNetworkStatus.fromMessage('Data: Network status: international_cut'),
      CoreNetworkStatus.internationalCut,
    );
    expect(
      CoreNetworkStatus.fromMessage('Data: Network status: udp_blocked'),
      CoreNetworkStatus.udpBlocked,
    );
    expect(
      CoreNetworkStatus.fromMessage('Data: Network status: later'),
      CoreNetworkStatus.unknown,
    );
    expect(CoreNetworkStatus.fromMessage('Data: VPN failed'), isNull);
  });

  test('a note only after a failed connect, and only for the network', () {
    final l10n = AppLocalizationsEn();
    String? note(ConnectionStatus s, CoreNetworkStatus n) =>
        NetworkStatusNote.textFor(l10n, s, n);
    expect(
      note(ConnectionStatus.error, CoreNetworkStatus.internationalCut),
      l10n.networkStatusCut,
    );
    expect(
      note(ConnectionStatus.error, CoreNetworkStatus.offline),
      l10n.networkStatusOffline,
    );
    expect(note(ConnectionStatus.error, CoreNetworkStatus.udpBlocked), isNull);
    expect(note(ConnectionStatus.error, CoreNetworkStatus.unknown), isNull);
    expect(
      note(ConnectionStatus.connected, CoreNetworkStatus.internationalCut),
      isNull,
    );
  });

  testWidgets('shows the cut note after a failed connect', (tester) async {
    await _pump(
      tester,
      ConnectionStatus.error,
      CoreNetworkStatus.internationalCut,
    );
    expect(find.text(AppLocalizationsEn().networkStatusCut), findsOneWidget);
  });

  testWidgets('shows nothing while disconnected', (tester) async {
    await _pump(
      tester,
      ConnectionStatus.disconnected,
      CoreNetworkStatus.internationalCut,
    );
    expect(find.byType(Text), findsNothing);
  });
}
