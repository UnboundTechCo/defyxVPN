import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:defyx_vpn/app/router/safe_back_button_dispatcher.dart';

void main() {
  // A route into a ShellRoute whose navigator isn't built until the next frame.
  GoRouter shellRouter() => GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('home')),
      ShellRoute(
        builder: (_, _, child) => child,
        routes: [
          GoRoute(path: '/shell', builder: (_, _) => const Text('shell')),
        ],
      ),
    ],
  );

  Future<void> pumpRouter(
    WidgetTester tester,
    GoRouter router,
    BackButtonDispatcher dispatcher,
  ) => tester.pumpWidget(
    MaterialApp.router(
      routerConfig: RouterConfig(
        routeInformationProvider: router.routeInformationProvider,
        routeInformationParser: router.routeInformationParser,
        routerDelegate: router.routerDelegate,
        backButtonDispatcher: dispatcher,
      ),
    ),
  );

  testWidgets('go_router throws on a back press before the shell is built', (
    tester,
  ) async {
    final router = shellRouter();
    addTearDown(router.dispose);
    final dispatcher = RootBackButtonDispatcher();
    await pumpRouter(tester, router, dispatcher);

    router.go('/shell');
    await expectLater(dispatcher.didPopRoute(), throwsA(isA<TypeError>()));
  });

  testWidgets('SafeBackButtonDispatcher handles that back press', (
    tester,
  ) async {
    final router = shellRouter();
    addTearDown(router.dispose);
    final dispatcher = SafeBackButtonDispatcher();
    await pumpRouter(tester, router, dispatcher);

    router.go('/shell');
    expect(await dispatcher.didPopRoute(), isTrue);

    await tester.pumpAndSettle();
    expect(find.text('shell'), findsOneWidget);
  });
}
