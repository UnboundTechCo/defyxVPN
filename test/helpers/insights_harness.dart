import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/insights/application/insights_provider.dart';
import 'package:defyx_vpn/features/insights/application/live_data_provider.dart';
import 'package:defyx_vpn/features/insights/domain/insights_summary.dart';
import 'package:defyx_vpn/features/insights/domain/live_data.dart';
import 'package:defyx_vpn/features/insights/presentation/insights_screen.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/application/security_report_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/security_report.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

export 'insights_fixtures.dart';

class _FixedConnection extends ConnectionStateNotifier {
  _FixedConnection(this.status);

  final ConnectionStatus status;

  @override
  ConnectionState build() => ConnectionState(status: status);
}

class _FixedLive extends LiveDataNotifier {
  _FixedLive(this.live);

  final LiveData live;

  @override
  LiveData build() => live;
}

/// The screen's providers, fixed: [status], [summary], at home in Iran
/// and leaving from Germany, with the core's [report], its last word, or
/// asking [reportPort] for it as the app does. [premium] is null while the
/// app doesn't know yet.
List<Override> insightsOverrides(
  ConnectionStatus status,
  InsightsSummary summary, {
  bool history = true,
  SecurityReport report = SecurityReport.unmeasured,
  SecurityReportPort? reportPort,
  bool? premium = true,
  LiveData live = const LiveData(),
}) => [
  liveDataProvider.overrideWith(() => _FixedLive(live)),
  premiumStatusProvider.overrideWithValue(premium),
  if (reportPort != null)
    securityReportPortProvider.overrideWithValue(reportPort)
  else ...[
    securityReportProvider.overrideWith((ref) async => report),
    securityReportPendingProvider.overrideWithValue(false),
  ],
  connectionStateProvider.overrideWith(() => _FixedConnection(status)),
  insightsSummaryProvider.overrideWith((ref) async => summary),
  insightsHistoryEnabledProvider.overrideWithValue(history),
  homeCountryProvider.overrideWith((ref) async => 'ir'),
  flagProvider.overrideWith((ref) async => 'de'),
];

/// Pumps the Insights screen on a [size] screen, with the design size the
/// app picks for it. With [settle] false it stops after the entrance, for
/// screens that keep animating. Without [history] it is as on TV.
Future<void> pumpInsights(
  WidgetTester tester, {
  required ConnectionStatus status,
  required InsightsSummary summary,
  Locale locale = const Locale('en'),
  Size size = const Size(393, 852),
  bool settle = true,
  bool history = true,
  SecurityReport report = SecurityReport.unmeasured,
  SecurityReportPort? reportPort,
  bool? premium = true,
  LiveData live = const LiveData(),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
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
      GoRoute(
        path: DefyxVPNRoutes.main.route,
        builder: (_, _) => const Text('home'),
      ),
      GoRoute(
        path: DefyxVPNRoutes.premium.route,
        builder: (_, _) => const Text('premium page'),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...insightsOverrides(
          status,
          summary,
          history: history,
          report: report,
          reportPort: reportPort,
          premium: premium,
          live: live,
        ),
        ...overrides,
      ],
      // As the app does: toasts, such as Clear history's, show above it.
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: appDesignSize(size),
          builder: (_, _) => MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }
}
