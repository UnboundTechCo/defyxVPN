import 'package:defyx_vpn/features/support/presentation/widgets/assistant_button.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The way into the chat: the sparkle button over the nav bar's info button
/// while [showButton], and "Do you need any help?" over it while [showHint].
/// Fills its parent; only the two take touches.
class AssistantEntry extends StatelessWidget {
  const AssistantEntry({
    super.key,
    required this.showButton,
    required this.showHint,
    required this.duration,
    required this.onTap,
  });

  final bool showButton;
  final bool showHint;

  /// How long the two take to come and go.
  final Duration duration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final right = NavBarMetrics.infoButtonMargin.w;
    final bottom = NavBarMetrics.assistantButtonBottom(context);
    final size = NavBarMetrics.assistantButtonSize.w;
    return Stack(
      children: [
        Positioned(
          right: right,
          bottom: bottom,
          child: AnimatedSwitcher(
            duration: duration,
            transitionBuilder: assistantPop,
            child: showButton
                ? AssistantButton(onTap: onTap)
                : const SizedBox.shrink(),
          ),
        ),
        // Before the button, its square corner over the button's shoulder,
        // and drawn over everything else.
        Positioned(
          right: right + size - 15.w,
          bottom: bottom + size - 18.w,
          child: AnimatedSwitcher(
            duration: duration,
            child: showHint
                ? AssistantHint(onTap: onTap)
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }
}
