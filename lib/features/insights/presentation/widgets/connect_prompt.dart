import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/vpn/application/vpn_tile_action.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// "Connect": goes home and connects there, the way the Quick Settings tile
/// does, so the home screen runs its usual checks.
class ConnectPrompt extends ConsumerWidget {
  const ConnectPrompt({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppButton(
    label: AppLocalizations.of(context).insightsConnect,
    onPressed: () {
      ref.read(vpnTileActionProvider.notifier).state = VpnTileAction.connect;
      context.go(DefyxVPNRoutes.main.route);
    },
  );
}
