import 'package:defyx_vpn/core/utils/toast_util.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/premium/application/register.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/open_support.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_conversation.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_header.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_notice.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/layout/main_screen_background.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Signs in to the device's guest account; true when it worked.
typedef GuestSignIn = Future<bool> Function(WidgetRef ref);

Future<bool> _guestSignIn(WidgetRef ref) => Register(ref: ref).guestModeLogin();

/// The Defyx Assistant chat (the nav bar's Assistant button). Someone who is
/// not signed in gets the device's guest account, so anyone can ask.
class AssistantChatScreen extends ConsumerStatefulWidget {
  const AssistantChatScreen({super.key, this.signInGuest = _guestSignIn});

  final GuestSignIn signInGuest;

  @override
  ConsumerState<AssistantChatScreen> createState() =>
      _AssistantChatScreenState();
}

class _AssistantChatScreenState extends ConsumerState<AssistantChatScreen> {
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
    final connection = ref.watch(connectionStateProvider);
    final keyboardOpen = View.of(context).viewInsets.bottom > 0;
    return MainScreenBackground(
      tone: connection.status.backgroundTone,
      child: SafeArea(
        bottom: false,
        child: Padding(
          // The nav bar floats over the bottom, and hides while typing.
          padding: EdgeInsets.only(
            bottom: keyboardOpen ? 0 : NavBarMetrics.coveredHeight(context),
          ),
          child: Column(
            children: [
              const ChatHeader(),
              Expanded(child: _body(AppLocalizations.of(context))),
            ],
          ),
        ),
      ),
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
