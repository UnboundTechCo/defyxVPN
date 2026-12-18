import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/usage_session.dart';
import 'package:defyx_vpn/features/insights/presentation/insights_screen.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixedConnection extends ConnectionStateNotifier {
  _FixedConnection(this.status);

  final ConnectionStatus status;

  @override
  ConnectionState build() => ConnectionState(status: status);
}

/// A fortnight of made-up use, for the screen's tests.
InsightsSummary sampleSummary(DateTime now) => InsightsSummary.from([
  for (var i = 0; i < 14; i++)
    UsageSession(
      start: DateTime(now.year, now.month, now.day - i, 9),
      duration: Duration(minutes: 20 + (i * 37) % 180),
      protocol: const ['XRAY', 'WARP', 'PSIPHON', 'OUTLINE', 'DNSTT'][i % 5],
      location: const ['de', 'us', 'gb', 'fr', 'nl', 'se'][i % 6],
    ),
], now);

Future<void> pumpInsights(
  WidgetTester tester, {
  required ConnectionStatus status,
  required InsightsSummary summary,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockStreamHandler(
    const EventChannel('com.defyx.vpn_events'),
    MockStreamHandler.inline(onListen: (_, _) {}),
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        connectionStateProvider.overrideWith(() => _FixedConnection(status)),
        insightsSummaryProvider.overrideWith((ref) async => summary),
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const InsightsScreen(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final now = DateTime.now();

  testWidgets('connected: secure shield, ticked checks and the usage', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: sampleSummary(now),
    );
    expect(find.text('yours to trust'), findsOneWidget);
    expect(find.bySemanticsLabel('Your connection is secure'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNWidgets(5));
    expect(find.text('WARP', skipOffstage: false), findsOneWidget);
    expect(find.text('FR', skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('not connected, no history: open shield and the empty note', (
    tester,
  ) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.disconnected,
      summary: InsightsSummary.from(const [], now),
    );
    expect(
      find.bySemanticsLabel("Your connection isn't secure"),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.radio_button_unchecked), findsNWidgets(5));
    expect(
      find.text('No activity yet. Connect and it shows up here.'),
      findsOneWidget,
    );
  });

  testWidgets('Persian lays out without overflow', (tester) async {
    await pumpInsights(
      tester,
      status: ConnectionStatus.connected,
      summary: sampleSummary(now),
      locale: const Locale('fa'),
    );
    expect(find.text('رفیق مطمئنته'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
