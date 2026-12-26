import 'package:defyx_vpn/app/router/app_router.dart';
import 'package:defyx_vpn/core/config/global_vars.dart';
import 'package:defyx_vpn/features/app_update/domain/update_store_url.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_ui_port.dart';
import 'package:defyx_vpn/features/vpn/presentation/private_dns_dialog.dart';
import 'package:defyx_vpn/features/vpn/presentation/unofficial_copy_dialog.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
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
  Future<void> showUnofficialCopy(BuildContext context) async {
    if (await UnofficialCopyDialog.show(context) != true) return;
    await openLink(updateStoreUrl(GlobalVars.appBuildType));
  }
}

final appVpnUiOverride = vpnUiPortProvider.overrideWith(AppVpnUi.new);
