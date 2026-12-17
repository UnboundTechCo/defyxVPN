import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The app's screens and their locations. The router that builds them lives
/// in app/router; features only need the names to move between them.
enum DefyxVPNRoutes {
  splash("/splash"),
  main("/main"),
  settings("/settings"),
  speedTest("/speedTest"),
  premium("/premium"),
  assistant("/assistant"),
  premiumMarketplace("/premium/marketplace"),
  splitTunnel("/settings/split_tunnel");

  final String route;
  const DefyxVPNRoutes(this.route);

  @override
  String toString() => name;
}

/// The navigator at the root of the router, for dialogs and pages shown
/// outside a screen's own context.
final rootNavigatorKey = GlobalKey<NavigatorState>();

/// The location the router shows, as a URI string ("/main", ...).
///
/// The router lives in app/, which overrides this in main.dart's
/// ProviderScope.
final currentRouteProvider = Provider<String>(
  (ref) => throw UnimplementedError(
    'currentRouteProvider must be overridden with the app router',
  ),
);
