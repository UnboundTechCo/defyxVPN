import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_chat_panel.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/assistant_button.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What the Defyx Assistant lays over the home screen: the round button
/// over the nav bar's info button, its hint, and the chat card that opens
/// in its place.
class AssistantLayerBody extends StatelessWidget {
  const AssistantLayerBody({
    super.key,
    required this.open,
    required this.hint,
    required this.button,
    required this.keyboardOpen,
    required this.signInGuest,
    required this.onOpen,
    required this.onClose,
  });

  final bool open;
  final bool hint;

  /// Whether the button shows while the chat is closed.
  final bool button;
  final bool keyboardOpen;
  final GuestSignIn signInGuest;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final duration = AnimationService().adjustDuration(
      const Duration(milliseconds: 220),
    );
    final buttonBottom = NavBarMetrics.assistantButtonBottom(context);
    final buttonRight = NavBarMetrics.infoButtonMargin.w;
    final buttonSize = NavBarMetrics.assistantButtonSize.w;
    final panelBottom = keyboardOpen ? 12.h : buttonBottom;
    final panelTop = MediaQuery.paddingOf(context).top + 16.h;

    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          // A tap beside the chat closes it; the nav bar stays usable.
          if (open)
            Positioned.fill(
              child: GestureDetector(
                key: const ValueKey('assistant-barrier'),
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
              ),
            ),
          Positioned(
            right: buttonRight + buttonSize - 12.w,
            bottom: buttonBottom + buttonSize * 0.62,
            child: AnimatedSwitcher(
              duration: duration,
              child: hint && button && !open
                  ? AssistantHint(onTap: onOpen)
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned(
            right: buttonRight,
            bottom: buttonBottom,
            child: AnimatedSwitcher(
              duration: duration,
              transitionBuilder: assistantPop,
              child: button && !open
                  ? AssistantButton(onTap: onOpen)
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned(
            left: NavBarMetrics.infoButtonMargin.w,
            right: NavBarMetrics.infoButtonMargin.w,
            bottom: panelBottom,
            child: Align(
              alignment: Alignment.bottomRight,
              child: AnimatedSwitcher(
                duration: duration,
                transitionBuilder: assistantGrow,
                child: open
                    ? AssistantChatPanel(
                        room: constraints.maxHeight - panelBottom - panelTop,
                        signInGuest: signInGuest,
                        onClose: onClose,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
