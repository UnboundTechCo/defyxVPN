import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_layer.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_assistant_chat.dart';

class _FakeAuth extends AuthNotifier {
  @override
  Future<AuthData> build() async => AuthData(email: '', isLoggedIn: true);
}

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() => const ConnectionState();

  void set(ConnectionStatus status) => state = ConnectionState(status: status);
}

final _button = find.byKey(const ValueKey('assistant-button'));
final _hint = find.byKey(const ValueKey('assistant-hint'));
final _panel = find.byKey(const ValueKey('assistant-panel'));

/// The layer over a stand-in home screen; [home] says whether it is on it.
Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required ValueNotifier<bool> home,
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
            body: ValueListenableBuilder(
              valueListenable: home,
              builder: (_, onHome, _) => Stack(
                children: [
                  const SizedBox.expand(),
                  Positioned.fill(
                    child: AssistantLayer(
                      visible: onHome,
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

void main() {
  setUp(() {
    AssistantLayer.debugReset();
    SharedPreferences.setMockInitialValues({AssistantSeen.key: true});
  });

  testWidgets('the sparkle opens the chat in its place; a tap beside it '
      'closes it', (tester) async {
    final container = await _pump(tester, home: ValueNotifier(true));

    expect(_button, findsOneWidget);
    expect(_panel, findsNothing);

    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(container.read(assistantOpenProvider), isTrue);
    expect(_panel, findsOneWidget);
    expect(_button, findsNothing);
    expect(find.text('DEFYX'), findsOneWidget);
    expect(await AssistantSeen.get(), isTrue);

    // Over the button, beside the chat.
    await tester.tapAt(const Offset(40, 80));
    await tester.pumpAndSettle();
    expect(container.read(assistantOpenProvider), isFalse);
    expect(_panel, findsNothing);
    expect(_button, findsOneWidget);
  });

  testWidgets('first run: "Do you need any help?" once, until opened', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final home = ValueNotifier(true);
    await _pump(tester, home: home);

    expect(_hint, findsNothing);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.text('Do you need any help?'), findsOneWidget);

    // It goes by itself, and comes back no more this run.
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(_hint, findsNothing);
    home.value = false;
    await tester.pump();
    home.value = true;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(_hint, findsNothing);
  });

  testWidgets('no first-run hint once the chat was opened before', (
    tester,
  ) async {
    await _pump(tester, home: ValueNotifier(true));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(_hint, findsNothing);
  });

  testWidgets('a failed connection offers help; the hint opens the chat', (
    tester,
  ) async {
    final container = await _pump(tester, home: ValueNotifier(true));

    (container.read(connectionStateProvider.notifier) as _Connection).set(
      ConnectionStatus.error,
    );
    await tester.pumpAndSettle();
    expect(_hint, findsOneWidget);

    await tester.tap(_hint);
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);
    expect(_hint, findsNothing);

    // Closed, the chat stops asking the server for news.
    container.read(assistantOpenProvider.notifier).state = false;
    await tester.pumpAndSettle();
  });

  testWidgets('only on the home screen; leaving it closes the chat', (
    tester,
  ) async {
    final home = ValueNotifier(true);
    final container = await _pump(tester, home: home);
    await tester.tap(_button);
    await tester.pumpAndSettle();
    expect(_panel, findsOneWidget);

    home.value = false;
    await tester.pumpAndSettle();
    expect(_panel, findsNothing);
    expect(_button, findsNothing);
    expect(container.read(assistantOpenProvider), isFalse);

    home.value = true;
    await tester.pumpAndSettle();
    expect(_button, findsOneWidget);
    expect(_panel, findsNothing);
  });
}
