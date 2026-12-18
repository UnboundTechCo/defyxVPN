// Support in the quick menu: the Defyx Assistant's chat where the assistant
// has its button, otherwise (it is hidden for now, and on TV) the ticket form
// on the website.

import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_launcher.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/application/open_support.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'helpers/app_fonts.dart';

const _urlLauncher = MethodChannel('plugins.flutter.io/url_launcher');

void main() {
  // Real letters: the test font's boxes are too wide for the menu's rows.
  setUpAll(loadAppFonts);

  testWidgets('Support opens the chat only where the assistant has a button', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    PackageInfo.setMockInitialValues(
      appName: 'Defyx',
      packageName: 'de.unboundtech.defyxvpn',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    final launched = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_urlLauncher, (call) async {
      launched.add((call.arguments as Map)['url'] as String);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(_urlLauncher, null));

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final router = GoRouter(
      initialLocation: DefyxVPNRoutes.main.route,
      routes: [
        GoRoute(
          path: DefyxVPNRoutes.main.route,
          builder: (_, _) => Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => showQuickMenu(context, ref),
                child: const Text('menu'),
              ),
            ),
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );

    await tester.tap(find.text('menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();

    final chat = NavBarMetrics.hasAssistantButton;
    expect(container.read(assistantOpenProvider), chat);
    expect(launched, chat ? isEmpty : [SupportEntry.ticketUrl]);
  });
}
