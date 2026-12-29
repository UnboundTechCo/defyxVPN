import 'dart:async';

import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/open_support.dart';
import 'package:defyx_vpn/features/support/application/support_desk_provider.dart';
import 'package:defyx_vpn/features/support/application/support_draft_provider.dart';
import 'package:defyx_vpn/features/support/domain/chat_ticket.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// What the chat's buttons do. When the server refuses, a toast says why;
/// what the person wrote stays in the draft.
class ChatActions {
  ChatActions(this._context, WidgetRef ref, {required this.tickets})
    : _l10n = AppLocalizations.of(_context),
      _chat = ref.read(assistantChatProvider.notifier),
      _desk = ref.read(supportDeskProvider.notifier),
      _draft = ref.read(supportDraftProvider.notifier);

  final BuildContext _context;
  final AppLocalizations _l10n;
  final AssistantChatNotifier _chat;
  final SupportDeskNotifier _desk;
  final SupportDraftNotifier _draft;

  /// Whether the user may open tickets (Premium).
  final bool tickets;

  /// The ticket form on the website.
  void openForm() => SupportEntry.openForm(title: _l10n.support);

  /// Over home; closing Premium comes back here.
  void getPremium() => _context.push(DefyxVPNRoutes.premium.route);

  void startWriting() => _draft.startWriting();

  /// Sends [text] to the assistant, or to the chat's own open ticket;
  /// [form]: what the person picked first. Whether it went.
  Future<bool> send(String text, {ChatForm? form}) async {
    final error = await _chat.send(
      text,
      requestId: _draft.requestId,
      form: form,
    );
    return _sent(error);
  }

  /// What they forgot, or their reply, on [ticket]. The chat's [own] ticket
  /// takes it as a chat message, which cleans it as every other one.
  Future<bool> writeOn(
    ChatTicket ticket,
    String text, {
    required bool own,
  }) async => own ? send(text) : _sent(await _desk.write(ticket.id, text));

  /// "Solved" under a reply of the assistant.
  Future<void> markSolved(int messageId) async =>
      _done(await _chat.markSolved(messageId));

  /// "Solved" on the ticket support answered: closes it.
  Future<void> closeTicket(ChatTicket ticket) async {
    if (!_done(await _desk.solved(ticket.id))) return;
    unawaited(_chat.refresh());
    if (_context.mounted) ToastUtil.showToast(_l10n.assistantThanks);
  }

  /// A ticket about the reply [messageId], or the latest question, once the
  /// dialog is confirmed. [waits]: it follows the support form's turns.
  Future<void> openTicket(int? messageId, {required bool waits}) async {
    final attachLogs = await askTicketLogs(
      _context,
      waits: waits,
      sharesSettings: _chat.sharesSettings,
    );
    if (attachLogs == null || !_context.mounted) return;
    final error = await _chat.openTicket(
      messageId,
      attachLogs: attachLogs,
      waits: waits,
    );
    _done(
      error,
      why: error?.statusCode == 403 ? _l10n.assistantTicketPremium : null,
    );
  }

  /// A message went, so the next one starts empty; or a toast says why not.
  bool _sent(ApiException? error) {
    if (error != null) return _refused(error);
    _draft.clear();
    return true;
  }

  /// A button did its work; text the person typed stays theirs to send.
  bool _done(ApiException? error, {String? why}) {
    if (error != null) return _refused(error, why: why);
    _draft.stopWriting();
    return true;
  }

  bool _refused(ApiException error, {String? why}) {
    if (!_context.mounted) return false;
    final turn = switch (error.code) {
      'WAIT_FOR_ANSWER' || 'TICKET_OPEN' => _l10n.supportFormHeldBack,
      'TICKET_CLOSED' => _l10n.supportFormClosed,
      _ => null,
    };
    if (turn != null) {
      // The ticket is not as the chat shows it: read both again.
      unawaited(_chat.refresh());
      unawaited(_desk.refresh());
    }
    final text = turn ?? why ?? _whyNotSent(error);
    if (text != null) ToastUtil.showToast(text);
    return false;
  }

  /// Nothing for 503: the chat itself says that it is switched off.
  String? _whyNotSent(ApiException error) => switch (error.statusCode) {
    503 => null,
    403 => _l10n.assistantPremiumOnly,
    429 => tickets ? _l10n.assistantTooMany : _l10n.assistantTooManyFree,
    _ => _l10n.assistantSendFailed,
  };
}
