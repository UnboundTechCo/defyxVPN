import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/home/application/config_nav_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_offer.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/config_nav/config_nav_panel.dart';
import 'package:defyx_vpn/features/vpn/domain/config_move.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';

/// Places the config navigator over the nav bar: as wide as the bar and
/// lined up with it, its lower half tucked behind it, and offers its next
/// config while the connection is bad (ConfigNavOffer). It stays away just
/// after a connect ([ConfigNav.waiting]) and while an ad shows, and rises
/// once the ad is gone; the offer doesn't wait. Fill the screen with it;
/// everywhere else, touches pass through.
class ConfigNavLayer extends StatelessWidget {
  const ConfigNavLayer({
    super.key,
    required this.nav,
    required this.adShowing,
    required this.onMove,
  });

  final ConfigNav nav;
  final bool adShowing;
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
            child: ClipRect(
              clipper: const _AboveTheTuck(),
              child: AnimatedSwitcher(
                duration: AnimationService().adjustDuration(
                  const Duration(milliseconds: 300),
                ),
                transitionBuilder: _riseFromTheBar,
                child: nav.visible && !nav.waiting && !adShowing
                    ? ConfigNavPanel(
                        key: const ValueKey('configNav'),
                        nav: nav,
                        onMove: onMove,
                        tuck: tuck,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Slides up from behind the bar, unseen at first: it fades in on the
  /// second half of the way.
  static Widget _riseFromTheBar(Widget child, Animation<double> animation) =>
      FadeTransition(
        opacity: animation.drive(
          CurveTween(curve: const Interval(0.5, 1, curve: Curves.easeIn)),
        ),
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      );
}

/// Cuts the panel off at the middle of the nav bar, where it ends at rest:
/// lower down, on its way up, its corners would stick out beside the bar's
/// round ends. Above it nothing is cut: the slider's bubble is there.
class _AboveTheTuck extends CustomClipper<Rect> {
  const _AboveTheTuck();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -size.height * 2, size.width * 2, size.height);

  @override
  bool shouldReclip(_AboveTheTuck oldClipper) => false;
}
