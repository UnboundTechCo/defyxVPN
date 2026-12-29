import 'package:defyx_vpn/app/bootstrap/channel_invite_trigger.dart';
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/app/router/top_page.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _urlLauncher = MethodChannel('plugins.flutter.io/url_launcher');
const _vpnEvents = EventChannel('com.defyx.vpn_events');

/// What app.dart does: attaches the trigger in initState.
class _Host extends ConsumerStatefulWidget {
  const _Host(this.router, this.locale);

  final GoRouter router;
  final Locale locale;

  @override
  ConsumerState<_Host> createState() => _HostState();
}

class _HostState extends ConsumerState<_Host> {
  @override
  void initState() {
    super.initState();
    ChannelInviteTrigger.attach(ref);
  }

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    designSize: const Size(393, 852),
    builder: (_, _) => MaterialApp.router(
      routerConfig: widget.router,
      theme: AppTheme.lightTheme,
      locale: widget.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
}

class ChannelInviteRig {
  ChannelInviteRig(this.tester, this.container, this.router, this.l10n);

  final WidgetTester tester;
  final ProviderContainer container;
  final GoRouter router;
  final AppLocalizations l10n;
  final launched = <String>[];

  Finder get invite => find.text(l10n.channelInviteTitle);

  ConnectionStateNotifier get _connection =>
      container.read(connectionStateProvider.notifier);

  Future<void> connect() async {
    _connection.setConnected();
    await tester.pump(ChannelInviteTrigger.delay);
    await tester.pumpAndSettle();
  }

  Future<void> disconnect() async {
    _connection.setDisconnected();
    await tester.pumpAndSettle();
  }
}

/// A new install on the main page, which is in the shell as in the app. When
/// [connected], the VPN is on before the app opens.
Future<ChannelInviteRig> pumpChannelInvite(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool connected = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view
    ..physicalSize = const Size(393, 852)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockStreamHandler(
    _vpnEvents,
    MockStreamHandler.inline(onListen: (_, _) {}),
  );
  addTearDown(() => messenger.setMockStreamHandler(_vpnEvents, null));
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: DefyxVPNRoutes.main.route,
    routes: [
      ShellRoute(
        builder: (_, _, child) => child,
        routes: [
          for (final page in [DefyxVPNRoutes.main, DefyxVPNRoutes.settings])
            GoRoute(path: page.route, builder: (_, _) => const Scaffold()),
        ],
      ),
    ],
  );
  final container = ProviderContainer(
    overrides: [topPageProvider.overrideWith((_) => TopPage(router))],
  );
  addTearDown(router.dispose);
  addTearDown(container.dispose);
  if (connected) {
    container.read(connectionStateProvider.notifier).setConnected();
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: _Host(router, locale),
    ),
  );
  await tester.pumpAndSettle();
  final rig = ChannelInviteRig(
    tester,
    container,
    router,
    lookupAppLocalizations(locale),
  );
  messenger.setMockMethodCallHandler(_urlLauncher, (call) async {
    rig.launched.add((call.arguments as Map)['url'] as String);
    return true;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(_urlLauncher, null));
  return rig;
}
