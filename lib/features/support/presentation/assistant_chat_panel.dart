import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_body.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_card.dart';
import 'package:defyx_vpn/shared/widgets/buttons/round_close_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Signs in to the device's guest account; true when it worked.
typedef GuestSignIn = Future<bool> Function(WidgetRef ref);

Future<bool> guestSignIn(WidgetRef ref) => Register(ref: ref).guestModeLogin();

/// The Defyx Assistant chat, on a card of see-through glass over the home
/// screen (AssistantLayer). As tall as the chat, up to the height it is given.
/// Someone who is not signed in gets the device's guest account, so anyone
/// can ask. With [onClose], a round × sits on top of the card to close it.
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

  /// The × on top of the card and Escape on a computer; the panel then
  /// takes focus as it opens.
  final VoidCallback? onClose;

  @override
  ConsumerState<AssistantChatPanel> createState() => _AssistantChatPanelState();
}

class _AssistantChatPanelState extends ConsumerState<AssistantChatPanel> {
  static const double _closeGap = 8;

  /// The height the × and its gap take from [AssistantChatPanel.room].
  double get _closeRowHeight => RoundCloseButton.size.w + _closeGap.h;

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
    final card = ChatCard(
      room: close == null ? widget.room : widget.room - _closeRowHeight,
      child: ChatBody(
        signInFailed: _signInFailed,
        onRetrySignIn: _ensureSignedIn,
      ),
    );
    if (close == null) return card;
    // As wide as the card can get, the × over its left corner.
    final panel = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: ChatCard.maxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // On the left in RTL locales too: menus never change sides.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.centerLeft,
              child: RoundCloseButton(
                key: const ValueKey('assistant-close'),
                onTap: close,
              ),
            ),
          ),
          SizedBox(height: _closeGap.h),
          card,
        ],
      ),
    );
    return Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            close();
            return null;
          },
        ),
      },
      child: FocusScope(autofocus: true, child: panel),
    );
  }
}
