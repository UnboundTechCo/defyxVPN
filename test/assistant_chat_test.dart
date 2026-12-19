import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_assistant_chat.dart';

void main() {
  test('reads every kind of entry the backend sends', () {
    final chat = AssistantChat.fromJson({
      'enabled': true,
      'waiting': true,
      'ticket': {'id': 40, 'title': 'No refund', 'status': 'answered'},
      'messages': [
        {
          'id': 'q1',
          'role': 'user',
          'text': 'Hi',
          'at': '2026-12-17T10:00:00Z',
        },
        {
          'id': 'a1',
          'role': 'assistant',
          'messageId': 1,
          'status': 'held',
          'text': null,
          'feedback': 'unsolved',
          'ticketOffered': true,
          'at': '2026-12-17T10:00:05Z',
        },
        {
          'id': 't40',
          'role': 'ticket',
          'ticketId': 40,
          'title': 'No refund',
          'status': 'closed',
          'at': '2026-12-17T10:01:00Z',
        },
        {
          'id': 'm9',
          'role': 'support',
          'ticketId': 40,
          'text': 'Done.',
          'at': '',
        },
        {'id': 'x', 'role': 'robot', 'text': 'from a newer backend'},
      ],
    });

    expect(chat.enabled, isTrue);
    expect(chat.waiting, isTrue);
    expect(chat.ticket?.id, 40);
    expect(chat.messages.map((m) => m.id), ['q1', 'a1', 't40', 'm9']);
    final held = chat.messages[1] as AssistantEntry;
    expect(held.status, ReplyStatus.held);
    expect(held.text, isNull);
    expect(held.solved, isFalse);
    expect(held.ticketOffered, isTrue);
    expect((chat.messages[2] as TicketEntry).ticket.status, 'closed');
    expect((chat.messages[3] as StaffEntry).text, 'Done.');
  });

  test('a reply status it does not know reads as failed', () {
    final entry = ChatEntry.fromJson({
      'id': 'a2',
      'role': 'assistant',
      'messageId': 2,
      'status': 'thinking_hard',
    });
    expect((entry as AssistantEntry).status, ReplyStatus.failed);
  });

  test('an off or empty answer is the chat switched off', () {
    final chat = AssistantChat.fromJson({'enabled': false});
    expect(chat.enabled, isFalse);
    expect(chat.messages, isEmpty);
  });

  test('only the newest reply, without an open ticket, takes the buttons', () {
    expect(chatOf([question(1, 'Hi'), reply(1)]).lastReply?.messageId, 1);
    expect(chatOf([reply(1), question(2, 'And?')]).lastReply, isNull);
    final ticket = const ChatTicket(id: 4, title: 'x', status: 'in_progress');
    expect(chatOf([reply(1)], ticket: ticket).lastReply, isNull);
  });
}
