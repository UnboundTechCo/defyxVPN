// The feedback toast on screen: it comes 9 s after a connect, not under
// another page, and goes after 5 s; a tap on Like takes it away at once, and
// a disconnect takes away an unanswered one.
import 'dart:async';
import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/presentation/config_feedback_host.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/recorded_analytics.dart';

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.connected);

  void set(ConnectionStatus status) => state = ConnectionState(status: status);
}

final _en = AppLocalizationsEn();

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  Map<String, Object> method = const {'label': 'Warp', 'enabled': true},
  RecordedAnalytics? analytics,
  ValueNotifier<bool>? hostShown,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shown = hostShown ?? ValueNotifier(true);
  addTearDown(shown.dispose);
  SharedPreferences.setMockInitialValues({});
  final storage = FakeSecureStorage();
  storage.values[flowLineKey] = jsonEncode([method]);
  final container = ProviderContainer(
    overrides: [
      connectionStateProvider.overrideWith(_Connection.new),
      secureStorageProvider.overrideWithValue(storage),
    ],
  );
  addTearDown(container.dispose);
  // The app has read its settings long before it asks.
  container.read(settingsProvider);
  container
      .read(groupStateProvider.notifier)
      .setGroupName('${method['label']}');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder(
                valueListenable: shown,
                builder: (_, shown, _) => shown
                    ? ConfigFeedbackHost(analytics: analytics)
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return container;
}

void main() {
  testWidgets('Like takes the toast away at once', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(seconds: 8));
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    await tester.tap(find.text(_en.configFeedbackLike.toUpperCase()));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });

  testWidgets('an answer about a plan names no plan', (tester) async {
    final analytics = RecordedAnalytics();
    await _pump(
      tester,
      method: {'label': 'Gold DE', 'isPremium': true, 'enabled': true},
      analytics: analytics,
    );
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_en.configFeedbackLike.toUpperCase()));
    await tester.pumpAndSettle();
    expect(analytics.events, ['config_feedback liked=true']);
    expect(analytics.methods, ['premium']);
  });

  testWidgets('a disconnect takes an unanswered toast away', (tester) async {
    final container = await _pump(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    (container.read(connectionStateProvider.notifier) as _Connection).set(
      ConnectionStatus.disconnected,
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });

  // The main screen goes (another page, a new language) while it asks: the
  // toast goes too, without rebuilding the toast list as the tree is locked.
  testWidgets('leaving the main screen takes the toast away', (tester) async {
    final hostShown = ValueNotifier(true);
    await _pump(tester, hostShown: hostShown);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    hostShown.value = false;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });

  testWidgets('the question goes by itself after 5 s', (tester) async {
    await _pump(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });

  // A page pushed over the main screen, like Premium, keeps it built.
  testWidgets('no question under a page over the main screen', (tester) async {
    await _pump(tester);
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            PageRouteBuilder<void>(
              transitionDuration: Duration.zero,
              pageBuilder: (_, _, _) => const Scaffold(body: Text('Premium')),
            ),
          ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text('Premium'), findsOneWidget);
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });
}
