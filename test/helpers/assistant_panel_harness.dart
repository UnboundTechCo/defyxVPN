import 'package:defyx_vpn/app/ports/app_feature_ui.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_tickets.dart';
import 'package:defyx_vpn/features/support/application/support_desk_provider.dart';
import 'package:defyx_vpn/features/support/application/ticket_settings_provider.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/data/support_desk_api.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_chat_panel.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

// Shared by the Defyx Assistant chat card tests.

class _FakeAuth extends AuthNotifier {
  _FakeAuth(this.loggedIn);

  final bool loggedIn;

  @override
  Future<AuthData> build() async => AuthData(email: '', isLoggedIn: loggedIn);
}

/// The assistant's greeting, over every chat.
const assistantGreeting =
    "Describe your issue in one message: what's wrong, what you've tried, "
    'and which connection method you use. One complete message gets you the '
    'best answer, fastest.';

/// The app settings a ticket carries here.
const testSettings = 'Kill switch: on';

/// The chat card alone, over a coloured page, in [locale] (English by
/// default), for a user with [premium] (who may open tickets) by default.
/// Under a router, the Premium screen is a page reading "Premium screen".
/// [desk]: the support form's server; without it the chat has no form.
/// [sharesDetails]: "Share device info", as an earlier run saved it.
Future<void> pumpAssistantPanel(
  WidgetTester tester, {
  required AssistantChatApi? api,
  SupportDeskApi? desk,
  bool loggedIn = true,
  GuestSignIn? signInGuest,
  Locale? locale,
  bool premium = true,
  bool sharesDetails = true,
  VoidCallback? onClose,
}) async {
  SharedPreferences.setMockInitialValues({
    if (!sharesDetails) 'assistant_share_details': false,
  });
  final prefs = await SharedPreferences.getInstance();
  final page = Scaffold(
    backgroundColor: Colors.indigo,
    body: Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 600),
        child: AssistantChatPanel(
          signInGuest: signInGuest ?? (_) async => true,
          onClose: onClose,
        ),
      ),
    ),
  );
  final router = GoRouter(
    initialLocation: '/main',
    routes: [
      GoRoute(path: '/main', builder: (_, _) => page),
      GoRoute(
        path: '/premium',
        builder: (_, _) => const Text('Premium screen'),
      ),
    ],
  );
  addTearDown(router.dispose);
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authProvider.overrideWith(() => _FakeAuth(loggedIn)),
        assistantChatApiProvider.overrideWith((ref) async => api),
        supportDeskApiProvider.overrideWith((ref) async => desk),
        chatDeviceProvider.overrideWith(
          (_) async => ChatDevice(platform: 'android'),
        ),
        ticketSettingsProvider.overrideWithValue(() async => testSettings),
        assistantTicketsAllowedProvider.overrideWithValue(premium),
        // For Settings › Diagnostics & Experiments, which the chat links to.
        hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
        languageProvider.overrideWith(() => LanguageNotifier(prefs)),
        ...appFeatureUiOverrides,
      ],
      child: ToastificationWrapper(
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
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Answers the dialog a ticket asks first, with app logs or without.
Future<void> confirmTicket(
  WidgetTester tester, {
  bool attachLogs = false,
}) async {
  await tester.pumpAndSettle();
  if (attachLogs) {
    await tester.tap(find.byKey(const ValueKey('chat-attach-logs')));
    await tester.pump();
  }
  await tester.tap(find.byKey(const ValueKey('chat-ticket-confirm')));
  await tester.pump();
}
