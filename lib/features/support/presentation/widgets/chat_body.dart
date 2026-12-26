import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_tickets.dart';
import 'package:defyx_vpn/features/support/application/support_desk_provider.dart';
import 'package:defyx_vpn/features/support/presentation/chat_actions.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_conversation.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_notice.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the chat card holds: the conversation, or a notice while it
/// loads, when it could not start or when it is switched off. Everyone may
/// ask the assistant (the server answers Premium users first); tickets, from
/// the chat or the website's form, are for Premium users, and everyone else
/// is offered Premium in their place.
class ChatBody extends ConsumerWidget {
  const ChatBody({
    super.key,
    required this.signInFailed,
    required this.onRetrySignIn,
    this.topInset = 0,
  });

  /// The guest account could not be signed in to.
  final bool signInFailed;
  final VoidCallback onRetrySignIn;

  /// The height at the top that a button lies over ([ChatConversation]).
  final double topInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tickets = ref.watch(assistantTicketsAllowedProvider);
    final actions = ChatActions(context, ref, tickets: tickets);
    final chat = ref.watch(assistantChatProvider);
    // Both at once, so the form doesn't take a text field's place later.
    final desk = ref.watch(supportDeskProvider).valueOrNull;
    if (signInFailed || (chat.hasError && !chat.isLoading)) {
      return ChatNotice(
        text: l10n.assistantStartFailed,
        action: l10n.assistantRetry,
        onAction: signInFailed
            ? onRetrySignIn
            : () => ref.invalidate(assistantChatProvider),
        secondAction: tickets ? l10n.assistantOpenForm : null,
        onSecondAction: actions.openForm,
      );
    }
    // Not `value`: while "Try again" reloads, it rethrows the last error.
    final view = chat.valueOrNull;
    if (view == null || desk == null) {
      return ChatNotice(text: l10n.assistantPreparing, loading: true);
    }
    if (!view.chat.enabled) {
      return ChatNotice(
        text: tickets ? l10n.assistantOff : l10n.assistantOffFree,
        action: tickets ? l10n.assistantOpenForm : l10n.assistantGetPremium,
        onAction: tickets ? actions.openForm : actions.getPremium,
      );
    }
    return ChatConversation(
      view: view,
      desk: desk,
      actions: actions,
      topInset: topInset,
    );
  }
}
