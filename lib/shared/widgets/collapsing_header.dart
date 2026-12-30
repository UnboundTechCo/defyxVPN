import 'dart:ui';

import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/collapsing_header_metrics.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';

export 'package:defyx_vpn/shared/widgets/collapsing_header_metrics.dart';

/// A page's back chevron and its title. Scrolling moves the title up beside
/// the chevron; then the bar stays, and the page scrolls behind its frost.
class CollapsingHeaderDelegate extends SliverPersistentHeaderDelegate {
  const CollapsingHeaderDelegate({
    required this.title,
    required this.onBack,
    required this.focusNode,
    required this.metrics,
    required this.shade,
  });

  final String title;
  final VoidCallback onBack;

  /// Holds the header's controls together for D-pad traversal.
  final FocusNode focusNode;
  final CollapsingHeaderMetrics metrics;

  /// The colour of the page's background behind the bar.
  final Color shade;

  /// Once collapsed, how far the page scrolls until the frost is complete.
  static const double _frostDistance = 16;

  @override
  double get maxExtent => metrics.expandedExtent;

  @override
  double get minExtent => metrics.collapsedExtent;

  @override
  bool shouldRebuild(CollapsingHeaderDelegate oldDelegate) => true;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final distance = metrics.collapseDistance;
    final t = clampDouble(shrinkOffset / distance, 0, 1);
    final frost = clampDouble((shrinkOffset - distance) / _frostDistance, 0, 1);
    final titleStart = metrics.titleStart(t);
    return Focus(
      focusNode: focusNode,
      includeSemantics: false,
      child: Stack(
        children: [
          Positioned.fill(
            child: _Frost(strength: frost, color: shade),
          ),
          PositionedDirectional(
            start: metrics.backStart,
            top: metrics.backTop(t),
            child: _BackChevron(metrics: metrics, onBack: onBack),
          ),
          PositionedDirectional(
            start: titleStart,
            // As wide as when expanded: only its scale changes.
            end: 2 * metrics.side - titleStart,
            top: metrics.titleTop(t),
            child: Transform.scale(
              scale: metrics.titleScale(t),
              alignment: AlignmentDirectional.topStart,
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: metrics.titleStyle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Blurs the page behind the header and fades it into the background's [color],
/// and keeps taps off it.
class _Frost extends StatelessWidget {
  const _Frost({required this.strength, required this.color});

  /// 0 (none, and nothing to paint) to 1.
  final double strength;
  final Color color;

  static const double _blur = 12;
  static const double _opacity = 0.6;

  @override
  Widget build(BuildContext context) {
    if (strength == 0) return const SizedBox.shrink();
    final blur = _blur * strength;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: ColoredBox(color: color.withValues(alpha: _opacity * strength)),
      ),
    );
  }
}

class _BackChevron extends StatelessWidget {
  const _BackChevron({required this.metrics, required this.onBack});

  final CollapsingHeaderMetrics metrics;
  final VoidCallback onBack;

  static const Color _color = Color(0xFFFFC927);

  @override
  Widget build(BuildContext context) {
    return TvFocusRing(
      shape: BoxShape.circle,
      child: Semantics(
        button: true,
        label: AppLocalizations.of(context).back,
        child: InkWell(
          onTap: onBack,
          autofocus: TvSupport.isTv,
          customBorder: const CircleBorder(),
          child: Padding(
            padding: EdgeInsets.all(metrics.backPadding),
            child: Icon(
              Icons.chevron_left,
              size: metrics.backIconSize,
              color: _color,
            ),
          ),
        ),
      ),
    );
  }
}
