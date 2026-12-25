import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_offer.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_panel.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';

/// Places the config navigator over the nav bar: as wide as the bar and
/// lined up with it, its lower half tucked behind it, and offers its next
/// config while the connection is slow (ConfigNavOffer). Fill the screen
/// with it; everywhere else, touches pass through.
class ConfigNavLayer extends StatelessWidget {
  const ConfigNavLayer({super.key, required this.nav, required this.onMove});

  final ConfigNav nav;
  final Future<bool> Function(ConfigMove move) onMove;

  @override
  Widget build(BuildContext context) {
    final barMiddle = NavBarMetrics.barMiddle(context);
    final tuck = NavBarMetrics.barTop(context) - barMiddle;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          ConfigNavOffer(onMove: onMove),
          Positioned(
            left: NavBarMetrics.barLeft(constraints.maxWidth),
            width: NavBarMetrics.barWidthIn(constraints.maxWidth),
            bottom: barMiddle,
            height: ConfigNavPanel.visibleHeight + tuck,
            child: AnimatedSwitcher(
              duration: AnimationService().adjustDuration(
                const Duration(milliseconds: 300),
              ),
              transitionBuilder: _riseFromTheBar,
              child: nav.visible
                  ? ConfigNavPanel(
                      key: const ValueKey('configNav'),
                      canGoBack: nav.canGoBack,
                      onMove: onMove,
                      tuck: tuck,
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _riseFromTheBar(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );
}
