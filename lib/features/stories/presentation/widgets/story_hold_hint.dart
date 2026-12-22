import 'dart:async';

import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/stories/application/story_marks.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "Hold to pause", under a story's bars: it comes [delay] after the story
/// starts ([running]), at once and with a light tick (unless Haptic Feedback
/// is off), and goes after [stay]. It shows once per install, and never to a
/// user who has already held a story. Touches go through it to
/// the story, so holding on it pauses too.
class StoryHoldHint extends ConsumerStatefulWidget {
  const StoryHoldHint({super.key, required this.running});

  /// The story plays: it is neither loading nor paused.
  final bool running;

  static const delay = Duration(milliseconds: 1500);
  static const stay = Duration(seconds: 3);

  @override
  ConsumerState<StoryHoldHint> createState() => _StoryHoldHintState();
}

class _StoryHoldHintState extends ConsumerState<StoryHoldHint> {
  Timer? _timer;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    if (widget.running) _wait();
  }

  @override
  void didUpdateWidget(StoryHoldHint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_visible || widget.running == oldWidget.running) return;
    widget.running ? _wait() : _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _wait() {
    _timer?.cancel();
    _timer = Timer(StoryHoldHint.delay, _show);
  }

  void _show() {
    final marks = ref.read(storyMarksProvider).valueOrNull;
    if (marks == null || marks.pauseLearned || marks.pauseHintShown) return;
    ref.read(storyMarksProvider.notifier).markPauseHintShown();
    if (ref.read(hapticsProvider)) HapticFeedback.selectionClick();
    setState(() => _visible = true);
    _timer = Timer(StoryHoldHint.stay, () => setState(() => _visible = false));
  }

  @override
  Widget build(BuildContext context) {
    // Held while it shows: it has done its work.
    final learned = ref.watch(
      storyMarksProvider.select((m) => m.valueOrNull?.pauseLearned ?? false),
    );
    return IgnorePointer(
      child: _visible && !learned
          ? const Center(child: _HintPill())
          : const SizedBox.shrink(),
    );
  }
}

class _HintPill extends StatelessWidget {
  const _HintPill();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.pause_rounded, size: 16.sp, color: Colors.white),
            SizedBox(width: 6.w),
            Text(
              AppLocalizations.of(context).storyHoldToPause,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
