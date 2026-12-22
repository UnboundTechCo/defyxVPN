import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_body.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_card.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_collapse_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signs in to the device's guest account; true when it worked.
typedef GuestSignIn = Future<bool> Function(WidgetRef ref);

Future<bool> guestSignIn(WidgetRef ref) => Register(ref: ref).guestModeLogin();

/// The Defyx Assistant chat, on a card of see-through glass over the home
/// screen (AssistantLayer). As tall as the chat, up to the height it is given.
/// Someone who is not signed in gets the device's guest account, so anyone
/// can ask. With [onClose], a chevron pinned at the top of the card, over
/// the messages, closes it.
class AssistantChatPanel extends ConsumerStatefulWidget {
  const AssistantChatPanel({
    super.key,
    this.signInGuest = guestSignIn,
    this.onClose,
    this.room = double.infinity,
  });

  final GuestSignIn signInGuest;

  /// The height there is for the card. It takes at most 560 of it, and
  /// 420 wide.
  final double room;

  /// The chevron at the top of the card and Escape on a computer; the panel
  /// then takes focus as it opens.
  final VoidCallback? onClose;

  @override
  ConsumerState<AssistantChatPanel> createState() => _AssistantChatPanelState();
}

class _AssistantChatPanelState extends ConsumerState<AssistantChatPanel> {
  Future<void>? _signingIn;
  bool _signInFailed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ensureSignedIn());
  }

  /// One sign-in at a time: the first frame and the auth state both ask.
  Future<void> _ensureSignedIn() =>
      _signingIn ??= _signIn().whenComplete(() => _signingIn = null);

  Future<void> _signIn() async {
    if (!mounted) return;
    final auth = await ref.read(authProvider.future);
    if (!mounted || auth.isLoggedIn) return;
    setState(() => _signInFailed = false);
    final signedIn = await widget.signInGuest(ref);
    if (mounted) setState(() => _signInFailed = !signedIn);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (_, next) {
      if (next.valueOrNull?.isLoggedIn == false) _ensureSignedIn();
    });
    final close = widget.onClose;
    final body = ChatBody(
      signInFailed: _signInFailed,
      onRetrySignIn: _ensureSignedIn,
      topInset: close == null ? 0 : ChatCollapseButton.extent,
    );
    final card = ChatCard(
      room: widget.room,
      child: close == null
          ? body
          : Stack(
              fit: StackFit.passthrough,
              children: [
                body,
                Positioned.fill(child: ChatCollapseButton(onTap: close)),
              ],
            ),
    );
    if (close == null) return card;
    return Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            close();
            return null;
          },
        ),
      },
      child: FocusScope(autofocus: true, child: card),
    );
  }
}
