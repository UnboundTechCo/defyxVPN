// The feedback toast on screen: it comes 9 s after a connect, a tap on
// Like takes it away at once, and a disconnect takes away an unanswered one.
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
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

class _Connection extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.connected);

  void set(ConnectionStatus status) => state = ConnectionState(status: status);
}

final _en = AppLocalizationsEn();

Future<ProviderContainer> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final container = ProviderContainer(
    overrides: [connectionStateProvider.overrideWith(_Connection.new)],
  );
  addTearDown(container.dispose);
  container.read(groupStateProvider.notifier).setGroupName('warp');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: ConfigFeedbackHost()),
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
}
