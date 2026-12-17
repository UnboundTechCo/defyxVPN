import 'dart:math' as math;

import 'package:defyx_vpn/core/utils/toast_util.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/open_support.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_conversation.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_notice.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/glass_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Signs in to the device's guest account; true when it worked.
typedef GuestSignIn = Future<bool> Function(WidgetRef ref);

Future<bool> guestSignIn(WidgetRef ref) => Register(ref: ref).guestModeLogin();

/// The Defyx Assistant chat, on a card of frosted glass over the home screen
/// (AssistantLayer). As tall as the chat, up to the height it is given.
/// Someone who is not signed in gets the device's guest account, so anyone
/// can ask.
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

  /// Escape on a computer; the panel then takes focus as it opens.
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

  AssistantChatNotifier get _chat => ref.read(assistantChatProvider.notifier);

  Future<bool> _send(String text) async {
    final error = await _chat.send(text);
    if (error == null) return true;
    if (mounted && error.statusCode != 503) {
      final l10n = AppLocalizations.of(context);
      ToastUtil.showToast(
        error.statusCode == 429
            ? l10n.assistantTooMany
            : l10n.assistantSendFailed,
      );
    }
    return false;
  }

  Future<void> _act(Future<ApiException?> request) async {
    final error = await request;
    if (error != null && mounted) {
      ToastUtil.showToast(AppLocalizations.of(context).assistantSendFailed);
    }
  }

  void _openForm() =>
      SupportEntry.openForm(title: AppLocalizations.of(context).support);

  @override
  Widget build(BuildContext context) {
    ref.listen(authProvider, (_, next) {
      if (next.value?.isLoggedIn == false) _ensureSignedIn();
    });
    final panel = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: 420,
        maxHeight: math.max(0, math.min(widget.room, 560.h)),
      ),
      child: GlassBox(
        key: const ValueKey('assistant-panel'),
        borderRadius: BorderRadius.circular(20.r),
        tint: 0.42,
        blur: 24,
        child: Material(
          type: MaterialType.transparency,
          child: _body(AppLocalizations.of(context)),
        ),
      ),
    );
    final close = widget.onClose;
    if (close == null) return panel;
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

  Widget _body(AppLocalizations l10n) {
    final chat = ref.watch(assistantChatProvider);
    if (_signInFailed || (chat.hasError && !chat.isLoading)) {
      return ChatNotice(
        text: l10n.assistantStartFailed,
        action: l10n.assistantRetry,
        onAction: () {
          if (_signInFailed) {
            _ensureSignedIn();
          } else {
            ref.invalidate(assistantChatProvider);
          }
        },
        secondAction: l10n.assistantOpenForm,
        onSecondAction: _openForm,
      );
    }
    final view = chat.value;
    if (view == null) {
      return ChatNotice(text: l10n.assistantPreparing, loading: true);
    }
    if (!view.chat.enabled) {
      return ChatNotice(
        text: l10n.assistantOff,
        action: l10n.assistantOpenForm,
        onAction: _openForm,
      );
    }
    return ChatConversation(
      view: view,
      onSend: _send,
      onSolved: (id) => _act(_chat.markSolved(id)),
      onTicket: (id) => _act(_chat.openTicket(id)),
    );
  }
}
