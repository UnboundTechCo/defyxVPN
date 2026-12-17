import 'package:defyx_vpn/app/shell/navbar/widgets/story_ring.dart';
import 'package:defyx_vpn/features/stories/application/stories_provider.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/features/stories/presentation/show_stories.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The round info button at the right of the nav bar (Figma "NavMenu v2").
///
/// While a story the user hasn't seen waits, it wears the story ring and a
/// tap opens the stories; otherwise a tap opens the quick menu
/// ([onOpenMenu]). [menuOpen] marks it while the quick menu is open.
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
    setState(() => _opening = true);
    final wait = Future<void>.delayed(NavInfoButton.openingTime);
    final stories = await ref.read(storiesProvider.future);
    final marks = await ref.read(storyMarksProvider.future);
    await wait;
    if (!mounted) return;
    setState(() => _opening = false);
    if (stories.isEmpty) {
      widget.onOpenMenu();
      return;
    }
    await showStories(
      context,
      stories: stories,
      start: firstUnseenIndex(stories, marks.seen),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ring = _opening || ref.watch(hasUnseenStoryProvider);
    final size = NavBarMetrics.infoButtonSize.w;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: ring ? l10n.stories : l10n.quickMenu,
      child: TvFocusable(
        focusNode: widget.focusNode,
        onTap: _onTap,
        shape: BoxShape.circle,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: ring ? 52.w : size,
                height: ring ? 52.w : size,
                decoration: const BoxDecoration(
                  color: Colors.black,
                  shape: BoxShape.circle,
                ),
              ),
              if (ring) StoryRing(size: size, opening: _opening),
              if (widget.menuOpen && !ring)
                Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: const BoxDecoration(
                    color: _selected,
                    shape: BoxShape.circle,
                  ),
                ),
              SvgPicture.asset(
                'assets/icons/nav_info.svg',
                width: 20.w,
                height: 20.w,
                colorFilter: ColorFilter.mode(
                  widget.menuOpen ? Colors.white : _icon,
                  BlendMode.srcIn,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
