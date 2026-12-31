import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/home/presentation/spoken_connection.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/shield_content.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/shield_painters.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart'
    as vpn;
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';

/// The shield the user taps to connect, with its loading sweep while
/// analyzing or disconnecting.
class ShieldButton extends StatelessWidget {
  const ShieldButton({
    super.key,
    required this.onTap,
    required this.status,
    required this.rotation,
    required this.size,
    required this.iconSize,
    required this.animationSize,
  });

  final VoidCallback onTap;
  final vpn.ConnectionStatus status;

  /// 0 to 1, repeating: where the loading sweep is.
  final Animation<double> rotation;
  final double size;
  final double iconSize;
  final double animationSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: status.spokenAction(l10n),
      value: status.spokenState(l10n),
      enabled: status.shieldWorks,
      child: _button(),
    );
  }

  Widget _button() {
    // TvFocusable is the single focus stop for the remote (focused at launch
    // on TV) and draws the focus ring; the InkWell only handles touch.
    return TvFocusable(
      onTap: onTap,
      autofocus: TvSupport.isTv,
      handleTaps: false,
      shape: BoxShape.circle,
      ringWidth: 3,
      fillWhenFocused: false,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Shield background/border
            AppIcons.shieldAnime(width: size, height: size),

            // Shield loading animation overlay (only for analyzing state)
            if (status == vpn.ConnectionStatus.analyzing ||
                status == vpn.ConnectionStatus.disconnecting)
              AnimatedBuilder(
                animation: rotation,
                builder: (context, child) {
                  return CustomPaint(
                    size: Size(size, size),
                    painter: ShieldLoadingPainter(
                      progress: rotation.value,
                      size: size,
                    ),
                  );
                },
              ),

            // All interactive content clipped to shield shape
            // Perfectly aligned with shield edges
            Positioned.fill(
              child: ClipPath(
                clipper: SvgShieldClipper(size: size),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  children: [
                    // Subtle gradient background inside shield
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(color: Colors.transparent),
                    ),

                    // Interactive material with InkWell
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTap,
                        canRequestFocus: false,
                        splashColor: Colors.white.withValues(alpha: 0.2),
                        highlightColor: Colors.white.withValues(alpha: 0.1),
                        child: Container(
                          width: size,
                          height: size,
                          alignment: Alignment.center,
                          child: ShieldContent(
                            status: status,
                            iconSize: iconSize,
                            animationSize: animationSize,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
