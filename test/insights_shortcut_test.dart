import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/main_screen/insights_shortcut.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('the shortcut opens the Insights screen', (tester) async {
    final router = GoRouter(
      initialLocation: DefyxVPNRoutes.main.route,
      routes: [
        GoRoute(
          path: DefyxVPNRoutes.main.route,
          builder: (_, _) => const Scaffold(body: InsightsShortcut()),
        ),
        GoRoute(
          path: DefyxVPNRoutes.insights.route,
          builder: (_, _) => const Text('insights page'),
        ),
      ],
    );
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Insights'));
    await tester.pumpAndSettle();
    expect(find.text('insights page'), findsOneWidget);
  });
}
