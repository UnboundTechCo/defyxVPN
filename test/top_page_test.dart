// The page on top of the router, which a crash report's screen, the VPN's
// ping on Home and the quick tile go by: after go, push and pop alike, as
// the router shows it, not as its route information provider last said.
import 'package:defyx_vpn/app/ports/app_vpn_ui.dart';
import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _main = '/main';
const _settings = '/settings';
const _splitTunnel = '/settings/split_tunnel';
const _premium = '/premium';

/// As in the app: Home, Preferences and Split tunnelling in a shell, and
/// Premium over it.
GoRouter _router({String initial = _main, GoRouterRedirect? redirect}) =>
    GoRouter(
      initialLocation: initial,
      redirect: redirect,
      routes: [
        ShellRoute(
          builder: (_, _, child) => child,
          routes: [
            for (final path in [_main, _settings, _splitTunnel])
              GoRoute(path: path, builder: (_, _) => Text(path)),
          ],
        ),
        GoRoute(path: _premium, builder: (_, _) => const Text(_premium)),
      ],
    );

/// The app's providers on [router], and every route [currentRouteProvider]
/// gives, heard from before the router builds, as CrashContext does.
Future<(ProviderContainer, List<String>)> _pump(
  WidgetTester tester,
  GoRouter router,
) async {
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [routerProvider.overrideWithValue(router), currentRouteOverride],
  );
  addTearDown(container.dispose);
  final routes = <String>[];
  container.listen(
    currentRouteProvider,
    (_, route) => routes.add(route),
    fireImmediately: true,
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
  return (container, routes);
}

Future<void> _settle(WidgetTester tester, void Function() step) async {
  step();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the current route follows go, push and pop', (tester) async {
    final router = _router();
    final (container, routes) = await _pump(tester, router);

    await _settle(tester, () => router.go(_settings));
    await _settle(tester, () => router.push(_splitTunnel));
    await _settle(tester, router.pop);
    await _settle(tester, () => router.push(_premium));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(_settings), findsOneWidget);
    expect(routes, [
      _main,
      _settings,
      _splitTunnel,
      _settings,
      _premium,
      _settings,
    ]);
    expect(container.read(currentRouteProvider), _settings);
  });

  testWidgets('a first page other than the initial location comes after the '
      'build, which may not change providers', (tester) async {
    final router = _router(
      initial: '/',
      redirect: (_, state) => state.uri.path == '/' ? _main : null,
    );
    final (_, routes) = await _pump(tester, router);

    expect(tester.takeException(), isNull);
    expect(find.text(_main), findsOneWidget);
    expect(routes, ['/', _main]);
  });

  testWidgets('the VPN hears of a pop and reads the page it was told of', (
    tester,
  ) async {
    final router = _router();
    final (container, _) = await _pump(tester, router);
    final ui = container.read(Provider(AppVpnUi.new));
    final heard = <String>[];
    ui.routeChanges.addListener(() => heard.add(ui.currentRoute));

    await _settle(tester, () => router.push(_premium));
    await _settle(tester, router.pop);

    expect(heard, [_premium, _main]);
    expect(ui.currentRoute, _main);
  });
}
