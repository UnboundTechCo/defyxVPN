import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_tickets.dart';
import 'package:defyx_vpn/features/support/application/open_support.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_conversation.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_notice.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_premium_teaser.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// What the chat card holds: the conversation, or a notice while it
/// loads, when it could not start, when it is switched off, or without
/// Premium. The assistant, its tickets and the website's ticket form are for
/// Premium users; a chat the support team is in stays open after it ends.
class ChatBody extends ConsumerWidget {
  const ChatBody({
    super.key,
    required this.signInFailed,
    required this.onRetrySignIn,
  });

  /// The guest account could not be signed in to.
  final bool signInFailed;
  final VoidCallback onRetrySignIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tickets = ref.watch(assistantTicketsAllowedProvider);
    void openForm() => SupportEntry.openForm(title: l10n.support);
    // Over home; closing Premium comes back here.
    void getPremium() => context.push(DefyxVPNRoutes.premium.route);
    final chat = ref.watch(assistantChatProvider);
    if (signInFailed || (chat.hasError && !chat.isLoading)) {
      return ChatNotice(
        text: l10n.assistantStartFailed,
        action: l10n.assistantRetry,
        onAction: signInFailed
            ? onRetrySignIn
            : () => ref.invalidate(assistantChatProvider),
        secondAction: tickets ? l10n.assistantOpenForm : null,
        onSecondAction: openForm,
      );
    }
    // Not `value`: while "Try again" reloads, it rethrows the last error.
    final view = chat.valueOrNull;
    if (view == null) {
      return ChatNotice(text: l10n.assistantPreparing, loading: true);
    }
    if (!view.chat.enabled) {
      return ChatNotice(
        text: tickets ? l10n.assistantOff : l10n.assistantOffFree,
        action: tickets ? l10n.assistantOpenForm : l10n.assistantGetPremium,
        onAction: tickets ? openForm : getPremium,
      );
    }
    if (!tickets && !view.chat.withSupport) {
      return ChatPremiumTeaser(onGetPremium: getPremium);
    }
    final notifier = ref.read(assistantChatProvider.notifier);
    return ChatConversation(
      view: view,
      onSend: (text) => _send(context, notifier, text, tickets: tickets),
      onSolved: (id) => _act(context, notifier.markSolved(id)),
      onTicket: (id) async {
        final attachLogs = await askTicketLogs(context);
        if (attachLogs == null || !context.mounted) return;
        await _act(context, notifier.openTicket(id, attachLogs: attachLogs));
      },
      tickets: tickets,
      onGetPremium: getPremium,
    );
  }

  /// Sends [text]; a toast says why when it did not go (none while the
  /// assistant is busy: the chat says so).
  Future<bool> _send(
    BuildContext context,
    AssistantChatNotifier notifier,
    String text, {
    required bool tickets,
  }) async {
    final l10n = AppLocalizations.of(context);
    final error = await notifier.send(text);
    if (error == null) return true;
    if (context.mounted && error.statusCode != 503) {
      ToastUtil.showToast(
        error.statusCode == 403
            ? l10n.assistantPremiumOnly
            : error.statusCode != 429
            ? l10n.assistantSendFailed
            : tickets
            ? l10n.assistantTooMany
            : l10n.assistantTooManyFree,
      );
    }
    return false;
  }

  /// "Solved" or "Open a ticket"; a toast when it failed. The server refuses
  /// a ticket (403) when it finds no Premium, e.g. once it ran out.
  Future<void> _act(BuildContext context, Future<ApiException?> request) async {
    final l10n = AppLocalizations.of(context);
    final error = await request;
    if (error == null || !context.mounted) return;
    ToastUtil.showToast(
      error.statusCode == 403
          ? l10n.assistantTicketPremium
          : l10n.assistantSendFailed,
    );
  }
}
