import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/insights/application/insights_connect.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_explainer.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/security_shield.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// The shield as a control. While the VPN is off a tap opens the VPN page
/// and connects there; while it connects the caption under it says so.
/// Any other time a tap explains what the shield shows.
class ShieldControl extends ConsumerWidget {
  const ShieldControl({super.key, required this.secure});

  final bool secure;

  /// The states the home screen's button connects from.
  static bool canConnect(ConnectionStatus status) => switch (status) {
    ConnectionStatus.disconnected ||
    ConnectionStatus.error ||
    ConnectionStatus.noInternet => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(connectionStateProvider.select((s) => s.status));
    final connect = canConnect(status);
    final caption =
        status == ConnectionStatus.loading ||
            status == ConnectionStatus.analyzing
        ? l10n.connecting
        : null;
    void connectOnHome() {
      // Started before leaving: it reads what it needs at once.
      ref.read(insightsConnectProvider)(ref);
      context.go(DefyxVPNRoutes.main.route);
    }

    void onTap() => connect
        ? connectOnHome()
        : InsightsExplainer.show(
            context,
            title: l10n.insightsShieldTitle,
            body: l10n.insightsShieldInfo,
          );
    // The caption hangs under the shield and takes no room, so the shield
    // is centered on the checks beside it.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TvFocusable(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Semantics(
            button: true,
            hint: connect ? l10n.insightsTapToConnect : null,
            child: SecurityShield(secure: secure),
          ),
        ),
        PositionedDirectional(
          top: SecurityShield.height.w,
          start: 0,
          width: SecurityShield.width.w,
          height: 36.h,
          child: AnimatedSwitcher(
            duration: InsightsStyle.still(context)
                ? Duration.zero
                : InsightsStyle.motion,
            child: caption == null
                ? const SizedBox.shrink()
                : Padding(
                    key: ValueKey(caption),
                    padding: EdgeInsets.only(top: 8.h),
                    child: ExcludeSemantics(
                      child: Text(
                        caption,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: InsightsStyle.item(
                          color: InsightsStyle.label,
                          size: 11,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
