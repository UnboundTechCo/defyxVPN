import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_tickets.dart';
import 'package:defyx_vpn/features/support/application/support_desk_provider.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_assistant_chat.dart';

// Shared by the Defyx Assistant layer tests.

class _FakeAuth extends AuthNotifier {
  @override
  Future<AuthData> build() async => AuthData(email: '', isLoggedIn: true);
}

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() => const ConnectionState();

  void set(ConnectionStatus status) => state = ConnectionState(status: status);
}

final assistantButton = find.byKey(const ValueKey('assistant-button'));
final assistantHint = find.byKey(const ValueKey('assistant-hint'));
final assistantPanel = find.byKey(const ValueKey('assistant-panel'));

/// Sets the connection's status, as the VPN would.
void setConnectionStatus(
  ProviderContainer container,
  ConnectionStatus status,
) => (container.read(connectionStateProvider.notifier) as _Connection).set(
  status,
);

/// The layer over a stand-in home screen; [home] says whether it is on it,
/// and [ad] whether an ad shows there.
Future<ProviderContainer> pumpAssistantLayer(
  WidgetTester tester, {
  required ValueNotifier<bool> home,
  ValueNotifier<bool>? ad,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [
      authProvider.overrideWith(_FakeAuth.new),
      connectionStateProvider.overrideWith(_Connection.new),
      assistantChatApiProvider.overrideWith(
        (ref) async => FakeAssistantChatApi(chatOf([])),
      ),
      supportDeskApiProvider.overrideWith((ref) async => null),
      assistantTicketsAllowedProvider.overrideWithValue(true),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            backgroundColor: Colors.indigo,
            body: ListenableBuilder(
              listenable: Listenable.merge([home, ad]),
              builder: (_, _) => Stack(
                children: [
                  const SizedBox.expand(),
                  Positioned.fill(
                    child: AssistantLayer(
                      visible: home.value,
                      adShowing: ad?.value ?? false,
                      keyboardOpen: false,
                      signInGuest: (_) async => true,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return container;
}
