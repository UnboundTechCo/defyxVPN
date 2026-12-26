import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the VPN needs from the app's UI: where the user is, and its
/// notices. app/ provides it (AppVpnUi), so the VPN neither
/// knows the router nor builds dialogs.
abstract interface class VpnUiPort {
  /// Notifies when the router shows another location.
  Listenable get routeChanges;

  /// The location the router shows, as a URI string.
  String get currentRoute;

  /// Shows the Private DNS notice for [host]. True when the user wants the
  /// network settings.
  Future<bool?> showPrivateDnsDialog(BuildContext context, String host);

  /// Tells the user that this app is a copy, [blocked] from connecting or
  /// not, and opens the original's page or file when they want it.
  Future<void> showUnofficialCopy(
    BuildContext context, {
    required bool blocked,
  });
}

/// Without the app's UI (tests, a bare container): no route changes and no
/// dialog.
class NoVpnUi implements VpnUiPort {
  const NoVpnUi();

  @override
  Listenable get routeChanges => const _Silent();

  @override
  String get currentRoute => '';

  @override
  Future<bool?> showPrivateDnsDialog(BuildContext context, String host) async =>
      null;

  @override
  Future<void> showUnofficialCopy(
    BuildContext context, {
    required bool blocked,
  }) async {}
}

class _Silent implements Listenable {
  const _Silent();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

/// Overridden in main.dart with the app's implementation.
final vpnUiPortProvider = Provider<VpnUiPort>((ref) => const NoVpnUi());
