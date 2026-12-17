import 'dart:async';

import 'package:defyx_vpn/features/support/application/assistant_button_shown.dart';
import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/presentation/assistant_chat_panel.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/assistant_layer_body.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The Defyx Assistant over the home screen: a round glass button with a
/// sparkle over the nav bar's info button, its "Do you need any help?" hint,
/// and the chat card it opens in its place. It lives in the shell, over the
/// screens and under the nav bar, and shows on the home screen only
/// ([visible]); leaving it closes the chat.
///
/// The hint shows once a run, when home and the button are in view, until
/// the user first opens the chat, and whenever a connection fails. For now
/// the button stays off standby ([assistantButtonShownProvider]).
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
  /// the system asks for a permission or the button is hidden: it waits
  /// until home and the button are in view.
  void _offerLater() {
    _hintTimer?.cancel();
    _hintTimer = Timer(_hintDelay, () async {
      if (!mounted) return;
      final life = WidgetsBinding.instance.lifecycleState;
      if (ModalRoute.isCurrentOf(context) == false ||
          (life != null && life != AppLifecycleState.resumed) ||
          !ref.read(assistantButtonShownProvider)) {
        _offerLater();
      } else if (!await AssistantSeen.get()) {
        _showHint();
      }
    });
  }

  void _showHint() {
    if (!mounted ||
        !widget.visible ||
        ref.read(assistantOpenProvider) ||
        !ref.read(assistantButtonShownProvider)) {
      return;
    }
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
    // A first-run hint still to come waits for the button.
    ref.listen(assistantButtonShownProvider, (_, shown) {
      if (!shown && _hint) _hideHint();
    });
    if (!widget.visible) return const SizedBox.shrink();

    return AssistantLayerBody(
      open: ref.watch(assistantOpenProvider),
      hint: _hint,
      button: ref.watch(assistantButtonShownProvider),
      keyboardOpen: widget.keyboardOpen,
      signInGuest: widget.signInGuest,
      onOpen: () => _setOpen(true),
      onClose: () => _setOpen(false),
    );
  }
}
