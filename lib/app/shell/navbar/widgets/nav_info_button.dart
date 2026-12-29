import 'dart:async';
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
/// ([onOpenMenu]). A double click is the shortcut to the menu while a story
/// waits; the story stays unseen. [menuOpen] marks it while the quick menu
/// is open.
///
/// Holding it for [holdTime] plays the stories already seen that are still
/// valid, with a light pulse as they open (unless Haptic Feedback is off):
/// a hidden extra, so without any nothing happens.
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

  /// The dashed ring shows this long, so the opening reads. A second click
  /// in this time makes it a double click.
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

  /// Runs while the stories open.
  Timer? _openingTimer;

  bool get _opening => _openingTimer != null;

  @override
  void dispose() {
    _openingTimer?.cancel();
    super.dispose();
  }

  Future<void> _onTap() async {
    if (_opening) {
      _stopOpening();
      widget.onOpenMenu();
      return;
    }
    if (!ref.read(hasUnseenStoryProvider)) {
      widget.onOpenMenu();
      return;
    }
    final stories = await ref.read(storiesProvider.future);
    if (!mounted) return;
    stories.isEmpty ? widget.onOpenMenu() : _play(stories);
  }

  Future<void> _onHold() async {
    if (_opening || !AppFeatures.stories) return;
    final stories = await ref.read(seenStoriesProvider.future);
    if (mounted && stories.isNotEmpty) _play(stories, pulse: true);
  }

  /// Turns the dashed ring for a moment, then opens [stories], with a light
  /// [pulse] if asked for.
  void _play(List<Story> stories, {bool pulse = false}) {
    if (_opening) return;
    final timer = Timer(NavInfoButton.openingTime, () {
      _stopOpening();
      if (pulse && ref.read(hapticsProvider)) HapticFeedback.lightImpact();
      showStories(context, stories: stories);
    });
    setState(() => _openingTimer = timer);
  }

  void _stopOpening() {
    _openingTimer?.cancel();
    setState(() => _openingTimer = null);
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
      // A screen reader has no double click.
      customSemanticsActions: {
        if (ring)
          CustomSemanticsAction(label: l10n.quickMenu): widget.onOpenMenu,
      },
      child: _HoldDetector(
        onHold: _onHold,
        child: TvFocusable(
          focusNode: widget.focusNode,
          onTap: _onTap,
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
