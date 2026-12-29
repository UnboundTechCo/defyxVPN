import 'dart:math' as math;

import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/show_stories.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/shared/widgets/tinted_svg.dart';

/// The round info button at the right of the nav bar (Figma "NavMenu v2").
///
/// While a story the user hasn't seen waits, it wears the story ring and a
/// tap opens the stories; otherwise a tap opens the quick menu
/// ([onOpenMenu]). [menuOpen] marks it while the quick menu is open.
///
/// Holding it opens the other one, with a light pulse (unless Haptic Feedback
/// is off): the quick menu while a story waits, which then stays unseen;
/// otherwise the stories already seen that are still valid, or nothing
/// without any. A finger or a mouse holds it for [holdTime], a remote or a
/// keyboard holds OK or Enter.
class NavInfoButton extends ConsumerStatefulWidget {
  const NavInfoButton({
    super.key,
    required this.focusNode,
    required this.onOpenMenu,
    this.menuOpen = false,
  });

  final FocusNode focusNode;
  final VoidCallback onOpenMenu;
  final bool menuOpen;

  /// The dashed ring shows at least this long, so the opening reads.
  static const openingTime = Duration(milliseconds: 400);

  static const holdTime = Duration(seconds: 1);

  /// The circle inside the ring, against the ring's size (Figma: 52 in 66).
  static const circleInRing = 52 / 66;

  @override
  ConsumerState<NavInfoButton> createState() => _NavInfoButtonState();
}

class _NavInfoButtonState extends ConsumerState<NavInfoButton> {
  static const Color _selected = Color(0xFF696969);
  static const Color _icon = Color(0xFF9A9999);

  bool _opening = false;

  Future<void> _onTap() async {
    if (_opening) return;
    if (!ref.read(hasUnseenStoryProvider)) {
      widget.onOpenMenu();
      return;
    }
    final stories = await ref.read(storiesProvider.future);
    if (!mounted) return;
    stories.isEmpty ? widget.onOpenMenu() : await _play(stories);
  }

  Future<void> _onHold() async {
    if (_opening || !AppFeatures.stories) return;
    if (ref.read(hasUnseenStoryProvider)) {
      _pulse();
      widget.onOpenMenu();
      return;
    }
    final stories = await ref.read(seenStoriesProvider.future);
    if (mounted && stories.isNotEmpty) await _play(stories, pulse: true);
  }

  /// Turns the dashed ring for a moment, then opens [stories], with a light
  /// [pulse] if asked for.
  Future<void> _play(List<Story> stories, {bool pulse = false}) async {
    if (_opening) return;
    setState(() => _opening = true);
    await Future<void>.delayed(NavInfoButton.openingTime);
    if (!mounted) return;
    setState(() => _opening = false);
    if (pulse) _pulse();
    await showStories(context, stories: stories);
  }

  void _pulse() {
    if (ref.read(hapticsProvider)) HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final ring = _opening || ref.watch(hasUnseenStoryProvider);
    final size = NavBarMetrics.infoButtonSize.w;
    // The ring is as tall as the nav bar beside it, on every screen.
    final ringSize = NavBarMetrics.barHeight(Theme.of(context).platform);
    final circle = ring ? ringSize * NavInfoButton.circleInRing : size;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: ring ? l10n.stories : l10n.quickMenu,
      // Not every screen reader can hold a button.
      customSemanticsActions: {
        if (ring)
          CustomSemanticsAction(label: l10n.quickMenu): widget.onOpenMenu,
      },
      child: _HoldDetector(
        onHold: _onHold,
        child: TvFocusable(
          focusNode: widget.focusNode,
          onTap: _onTap,
          onSelectLongPress: _onHold,
          shape: BoxShape.circle,
          child: SizedBox.square(
            dimension: size,
            // The ring may be taller than the button; the button's place in
            // the bar doesn't change with it.
            child: OverflowBox(
              minWidth: 0,
              minHeight: 0,
              maxWidth: math.max(size, ringSize),
              maxHeight: math.max(size, ringSize),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: circle,
                    height: circle,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (ring) StoryRing(size: ringSize, opening: _opening),
                  if (widget.menuOpen && !ring)
                    Container(
                      width: 48.w,
                      height: 48.w,
                      decoration: const BoxDecoration(
                        color: _selected,
                        shape: BoxShape.circle,
                      ),
                    ),
                  TintedSvg(
                    'assets/icons/nav_info.svg',
                    color: widget.menuOpen ? Colors.white : _icon,
                    width: 20.w,
                    height: 20.w,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Calls [onHold] once [child] is held for [NavInfoButton.holdTime]; shorter
/// presses stay taps.
class _HoldDetector extends StatelessWidget {
  const _HoldDetector({required this.onHold, required this.child});

  final VoidCallback onHold;
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    gestures: {
      LongPressGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(duration: NavInfoButton.holdTime),
            (recognizer) => recognizer.onLongPress = onHold,
          ),
    },
    child: child,
  );
}
