import 'package:flutter/material.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:defyx_vpn/shared/widgets/focus_ring_overlay.dart';

/// Draws the app's focus ring around [child] while a focusable widget inside
/// it (an [InkWell], [IconButton], [PopupMenuButton], …) has remote/keyboard
/// focus.
///
/// Material controls show focus as ink, which is painted on the nearest
/// [Material] underneath the content. The app's dark screens paint their
/// background above the Scaffold's Material, so that ink is never visible;
/// this ring is drawn on top instead. The child keeps handling focus and keys.
class TvFocusRing extends StatefulWidget {
  const TvFocusRing({
    super.key,
    required this.child,
    this.enabled = true,
    this.shape = BoxShape.rectangle,
    this.borderRadius,
    this.ringOutset = 0,
    this.fillWhenFocused = true,
  });

  final Widget child;

  /// When false no ring is drawn, e.g. while the wrapped control is inactive
  /// but contains another focusable control with its own ring.
  final bool enabled;
  final BoxShape shape;
  final BorderRadius? borderRadius;
  final double ringOutset;
  final bool fillWhenFocused;

  @override
  State<TvFocusRing> createState() => _TvFocusRingState();
}

class _TvFocusRingState extends State<TvFocusRing> {
  bool _hasFocus = false;
  late FocusHighlightMode _highlightMode;

  @override
  void initState() {
    super.initState();
    _highlightMode = FocusManager.instance.highlightMode;
    FocusManager.instance.addHighlightModeListener(_handleHighlightModeChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(
      _handleHighlightModeChange,
    );
    super.dispose();
  }

  void _handleHighlightModeChange(FocusHighlightMode mode) {
    if (!mounted || mode == _highlightMode) return;
    setState(() => _highlightMode = mode);
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (hasFocus) {
        if (mounted && hasFocus != _hasFocus) {
          setState(() => _hasFocus = hasFocus);
        }
      },
      child: FocusRingOverlay(
        visible:
            widget.enabled &&
            _hasFocus &&
            _highlightMode == FocusHighlightMode.traditional,
        shape: widget.shape,
        borderRadius: widget.borderRadius,
        color: TvFocusable.focusRingColor,
        width: 2,
        outset: widget.ringOutset,
        fill: widget.fillWhenFocused,
        child: widget.child,
      ),
    );
  }
}
