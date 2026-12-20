import 'dart:async';

import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_chat_panel.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/assistant_button.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The Defyx Assistant over the home screen: a round glass button with a
/// sparkle over the nav bar's info button, its "Do you need any help?" hint,
/// and the chat card it opens in its place. It lives in the shell, over the
/// screens and under the nav bar, and shows on the home screen only
/// ([visible]); leaving it closes the chat.
///
/// The hint shows once a run, when home is in view, until the user first
/// opens the chat, and whenever a connection fails.
class AssistantLayer extends ConsumerStatefulWidget {
  const AssistantLayer({
    super.key,
    required this.visible,
    required this.keyboardOpen,
    this.signInGuest = guestSignIn,
  });

  final bool visible;

  /// The chat then sits just over the keyboard, the nav bar being hidden.
  final bool keyboardOpen;
  final GuestSignIn signInGuest;

  /// Lets a test see the first-run hint again.
  @visibleForTesting
  static void debugReset() => _AssistantLayerState._offered = false;

  @override
  ConsumerState<AssistantLayer> createState() => _AssistantLayerState();
}

class _AssistantLayerState extends ConsumerState<AssistantLayer> {
  /// The first-run hint was offered in this run.
  static bool _offered = false;

  static const _hintDelay = Duration(milliseconds: 1500);
  static const _hintTime = Duration(seconds: 6);

  bool _hint = false;
  Timer? _hintTimer;

  @override
  void initState() {
    super.initState();
    if (widget.visible) _offerOnce();
  }

  @override
  void didUpdateWidget(AssistantLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) _offerOnce();
    if (!widget.visible && oldWidget.visible) {
      _hintTimer?.cancel();
      _hint = false;
      // Not while the shell builds.
      Future.microtask(() {
        if (mounted && !widget.visible) _setOpen(false);
      });
    }
  }

  @override
  void dispose() {
    _hintTimer?.cancel();
    super.dispose();
  }

  void _offerOnce() {
    if (_offered) return;
    _offered = true;
    _offerLater();
  }

  /// Not under a dialog, such as the first run's privacy notice, nor while
  /// the system asks for a permission: it waits until home is in view.
  void _offerLater() {
    _hintTimer?.cancel();
    _hintTimer = Timer(_hintDelay, () async {
      if (!mounted) return;
      final life = WidgetsBinding.instance.lifecycleState;
      if (ModalRoute.isCurrentOf(context) == false ||
          (life != null && life != AppLifecycleState.resumed)) {
        _offerLater();
      } else if (!await AssistantSeen.get()) {
        _showHint();
      }
    });
  }

  void _showHint() {
    if (!mounted || !widget.visible || ref.read(assistantOpenProvider)) return;
    _hintTimer?.cancel();
    setState(() => _hint = true);
    _hintTimer = Timer(_hintTime, _hideHint);
  }

  void _hideHint() {
    _hintTimer?.cancel();
    if (mounted && _hint) setState(() => _hint = false);
  }

  void _setOpen(bool open) =>
      ref.read(assistantOpenProvider.notifier).state = open;

  @override
  Widget build(BuildContext context) {
    ref.listen(connectionStateProvider.select((s) => s.status), (
      previous,
      next,
    ) {
      if (next == ConnectionStatus.error && previous != next) _showHint();
    });
    ref.listen(assistantOpenProvider, (_, open) {
      if (!open) return;
      _hideHint();
      AssistantSeen.mark();
    });
    if (!widget.visible) return const SizedBox.shrink();

    final open = ref.watch(assistantOpenProvider);
    final duration = AnimationService().adjustDuration(
      const Duration(milliseconds: 220),
    );
    final buttonBottom = NavBarMetrics.assistantButtonBottom(context);
    final buttonRight = NavBarMetrics.infoButtonMargin.w;
    final buttonSize = NavBarMetrics.assistantButtonSize.w;
    final panelBottom = widget.keyboardOpen ? 12.h : buttonBottom;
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
                onTap: () => _setOpen(false),
              ),
            ),
          Positioned(
            right: buttonRight,
            bottom: buttonBottom,
            child: AnimatedSwitcher(
              duration: duration,
              transitionBuilder: assistantPop,
              child: open
                  ? const SizedBox.shrink()
                  : AssistantButton(onTap: () => _setOpen(true)),
            ),
          ),
          // Above the button, clear of it, and drawn over everything else.
          Positioned(
            right: buttonRight,
            bottom: buttonBottom + buttonSize + 8.h,
            child: AnimatedSwitcher(
              duration: duration,
              child: _hint && !open
                  ? AssistantHint(onTap: () => _setOpen(true))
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
                        signInGuest: widget.signInGuest,
                        onClose: () => _setOpen(false),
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
