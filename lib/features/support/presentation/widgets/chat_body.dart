import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/utils/toast_util.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/assistant_tickets.dart';
import 'package:defyx_vpn/features/support/application/open_support.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_conversation.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_notice.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// What the chat card holds: the conversation, or a notice while it
/// loads, when it could not start, or when it is switched off.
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
    void openForm() => SupportEntry.openForm(title: l10n.support);
    final chat = ref.watch(assistantChatProvider);
    if (signInFailed || (chat.hasError && !chat.isLoading)) {
      return ChatNotice(
        text: l10n.assistantStartFailed,
        action: l10n.assistantRetry,
        onAction: signInFailed
            ? onRetrySignIn
            : () => ref.invalidate(assistantChatProvider),
        secondAction: l10n.assistantOpenForm,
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
        text: l10n.assistantOff,
        action: l10n.assistantOpenForm,
        onAction: openForm,
      );
    }
    final notifier = ref.read(assistantChatProvider.notifier);
    final tickets = ref.watch(assistantTicketsAllowedProvider);
    return ChatConversation(
      view: view,
      onSend: (text) => _send(context, notifier, text, tickets: tickets),
      onSolved: (id) => _act(context, notifier.markSolved(id)),
      onTicket: (id) => _act(context, notifier.openTicket(id)),
      tickets: tickets,
      // Leaving home closes the chat.
      onGetPremium: () => context.go(DefyxVPNRoutes.premium.route),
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
        error.statusCode != 429
            ? l10n.assistantSendFailed
            : tickets
            ? l10n.assistantTooMany
            : l10n.assistantTooManyFree,
      );
    }
    return false;
  }

  /// "Solved" or "Open a ticket"; a toast when it failed.
  Future<void> _act(BuildContext context, Future<ApiException?> request) async {
    final failed = AppLocalizations.of(context).assistantSendFailed;
    final error = await request;
    if (error != null && context.mounted) ToastUtil.showToast(failed);
  }
}
