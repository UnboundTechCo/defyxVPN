import 'dart:async';

import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:defyx_vpn/features/vpn/domain/original_app_source.dart';
import 'package:defyx_vpn/features/vpn/presentation/private_dns_dialog.dart';
import 'package:defyx_vpn/features/vpn/presentation/unofficial_copy_dialog.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The VPN's view of the app: the router and the VPN's dialogs.
class AppVpnUi implements VpnUiPort {
  AppVpnUi(this._ref);

  final Ref _ref;

  // Both from the page on top, which also tells of a page popped: a
  // listener reads the page it was told of.
  @override
  Listenable get routeChanges => _ref.read(topPageProvider);

  @override
  String get currentRoute => _ref.read(topPageProvider).location;

  @override
  Future<bool?> showPrivateDnsDialog(BuildContext context, String host) =>
      PrivateDnsDialog.show(context, host);

  @override
  Future<void> showUnofficialCopy(
    BuildContext context, {
    required bool blocked,
  }) => UnofficialCopyDialog.show(
    context,
    blocked: blocked,
    onOpen: (source) => unawaited(_openOriginal(source)),
  );

  /// Copies are only recognized on Android (AppIntegrity).
  Future<void> _openOriginal(OriginalAppSource source) async {
    final device = await DeviceInfoPlugin().androidInfo;
    await openLink(source.url(device.supportedAbis));
  }
}

final appVpnUiOverride = vpnUiPortProvider.overrideWith(AppVpnUi.new);
