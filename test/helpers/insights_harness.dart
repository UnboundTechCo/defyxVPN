import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/domain/insights_history.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/speed_record.dart';
import 'package:defyx_vpn/features/insights/presentation/insights_screen.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FixedConnection extends ConnectionStateNotifier {
  _FixedConnection(this.status);

  final ConnectionStatus status;

  @override
  ConnectionState build() => ConnectionState(status: status);
}

/// A made-up week: protected time each day, attempts over three methods and
/// two speed tests.
InsightsHistory sampleHistory(DateTime now) {
  var history = const InsightsHistory();
  for (var i = 0; i < 7; i++) {
    final day = DateTime(now.year, now.month, now.day - i, 9);
    history = history
        .addProtected(day, day.add(Duration(minutes: 20 + (i * 37) % 180)))
        .addAttempt(
          day,
          connected: true,
          method: 'XRAY',
          took: Duration(seconds: 4 + i),
        )
        .addAttempt(
          day,
          connected: i.isEven,
          method: 'WARP',
          took: const Duration(seconds: 9),
        );
  }
  final today =
      '${now.year}-${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
  return history
      .addAttempt(now, connected: false, method: 'PSIPHON')
      .addSpeed(SpeedRecord(day: today, download: 18.4, upload: 6.2, ping: 92))
      .addSpeed(SpeedRecord(day: today, download: 24.9, upload: 8.1, ping: 85));
}

/// Pumps the Insights screen at /insights, with /main showing "home".
Future<void> pumpInsights(
  WidgetTester tester, {
  required ConnectionStatus status,
  required InsightsSummary summary,
  Locale locale = const Locale('en'),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockStreamHandler(
    const EventChannel('com.defyx.vpn_events'),
    MockStreamHandler.inline(onListen: (_, _) {}),
  );
  final router = GoRouter(
    initialLocation: DefyxVPNRoutes.insights.route,
    routes: [
      GoRoute(
        path: DefyxVPNRoutes.insights.route,
        builder: (_, _) => const InsightsScreen(),
      ),
      for (final route in [
        DefyxVPNRoutes.main,
        DefyxVPNRoutes.settings,
        DefyxVPNRoutes.speedTest,
      ])
        GoRoute(path: route.route, builder: (_, _) => Text(route.name)),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        connectionStateProvider.overrideWith(() => _FixedConnection(status)),
        insightsSummaryProvider.overrideWith((ref) async => summary),
        insightsHistoryEnabledProvider.overrideWithValue(true),
        homeCountryProvider.overrideWith((ref) async => 'ir'),
        flagProvider.overrideWith((ref) async => 'de'),
        pingProvider.overrideWith((ref) => '85'),
        ...overrides,
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp.router(
          routerConfig: router,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
