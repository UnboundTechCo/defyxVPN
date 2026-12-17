import 'dart:async';
import 'dart:math' as math;

import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_chat_panel.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/widgets/glass_box.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Defyx Assistant over the home screen: a round glass button with a
/// sparkle over the nav bar's info button, its "Do you need any help?" hint,
/// and the chat card it opens in its place. It lives in the shell, over the
/// screens and under the nav bar, and shows on the home screen only
/// ([visible]); leaving it closes the chat.
///
/// The hint shows once a run until the user first opens the chat, and
/// whenever a connection fails.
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
    _hintTimer?.cancel();
    _hintTimer = Timer(_hintDelay, () async {
      if (await AssistantSeen.get()) return;
      _showHint();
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
            right: buttonRight + buttonSize - 12.w,
            bottom: buttonBottom + buttonSize * 0.62,
            child: AnimatedSwitcher(
              duration: duration,
              child: _hint && !open
                  ? _AssistantHint(onTap: () => _setOpen(true))
                  : const SizedBox.shrink(),
            ),
          ),
          Positioned(
            right: buttonRight,
            bottom: buttonBottom,
            child: AnimatedSwitcher(
              duration: duration,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: animation,
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: open
                  ? const SizedBox.shrink()
                  : _AssistantButton(onTap: () => _setOpen(true)),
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
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    alignment: Alignment.bottomRight,
                    scale: Tween(begin: 0.9, end: 1.0).animate(animation),
                    child: child,
                  ),
                ),
                child: open
                    ? ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 420,
                          maxHeight: math.max(
                            0,
                            math.min(
                              constraints.maxHeight - panelBottom - panelTop,
                              560.h,
                            ),
                          ),
                        ),
                        // Escape closes it on a computer.
                        child: Actions(
                          actions: {
                            DismissIntent: CallbackAction<DismissIntent>(
                              onInvoke: (_) => _setOpen(false),
                            ),
                          },
                          child: FocusScope(
                            autofocus: true,
                            child: AssistantChatPanel(
                              signInGuest: widget.signInGuest,
                            ),
                          ),
                        ),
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

/// The round glass button with the sparkle.
class _AssistantButton extends StatelessWidget {
  const _AssistantButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final size = NavBarMetrics.assistantButtonSize.w;
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).assistantTitle,
      child: TvFocusable(
        key: const ValueKey('assistant-button'),
        onTap: onTap,
        shape: BoxShape.circle,
        child: GlassBox(
          circle: true,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: SvgPicture.asset(
                'assets/icons/sparkle.svg',
                width: 22.w,
                height: 22.w,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Do you need any help?" beside the button; a tap opens the chat.
class _AssistantHint extends StatelessWidget {
  const _AssistantHint({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('assistant-hint'),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 220.w),
        child: GlassBox(
          borderRadius: BorderRadius.circular(18.r),
          tint: 0.24,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.h, 22.w, 10.h),
            child: Text(
              AppLocalizations.of(context).assistantHint,
              style: TextStyle(color: Colors.white, fontSize: 13.sp),
            ),
          ),
        ),
      ),
    );
  }
}
