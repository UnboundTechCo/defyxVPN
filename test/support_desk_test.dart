import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/chat_line.dart';
import 'package:defyx_vpn/features/support/domain/chat_turn.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_assistant_chat.dart';
import 'helpers/fake_support_desk.dart';

final _desk = SupportDesk.fromJson(deskJson());
final _soon = at.add(const Duration(minutes: 5));

ChatTurn _turn(
  AssistantChat chat, {
  SupportDesk? desk,
  bool sending = false,
  bool writing = false,
  DateTime? now,
}) => chatTurnOf(
  chat,
  desk ?? _desk,
  now: now ?? _soon,
  sending: sending,
  writing: writing,
);

ChatTicket _ticket({
  bool waits = true,
  bool canReply = false,
  String status = 'in_progress',
}) => ChatTicket(
  id: 40,
  title: 'VPN',
  status: status,
  waits: waits,
  canReply: canReply,
);

void main() {
  group('the desk', () {
    test('reads the questions in the language of the app', () {
      final [connection, payment, other] = _desk.topics;
      expect(connection.label.of('fa'), 'اتصال');
      // The form calls Chinese "ch"; a language it lacks reads English.
      expect(connection.label.of('zh'), 'Connection (ch)');
      expect(connection.label.of('tr'), 'Connection');
      expect(connection.fields.map((field) => field.key), [
        'device',
        'network',
        'problem',
      ]);
      expect(payment.fields.single.options, isEmpty);
      expect(other.fields, isEmpty);
    });

    test('is off when switched off, or without anything to pick', () {
      expect(SupportDesk.fromJson(deskJson(enabled: false)).enabled, isFalse);
      expect(SupportDesk.fromJson({'enabled': true}).enabled, isFalse);
      expect(SupportDesk.fromJson(const {}).ticket, isNull);
    });

    test('has the ticket from the website with its messages', () {
      final ticket = SupportDesk.fromJson(
        deskJson(ticket: webTicket(answered: true)),
      ).ticket!;
      expect(ticket.ticket.id, 71);
      expect(ticket.ticket.waits, isTrue);
      expect(ticket.ticket.canReply, isTrue);
      expect(ticket.entries, [
        isA<TicketEntry>(),
        isA<UserEntry>(),
        isA<StaffEntry>(),
      ]);
    });
  });

  group('the draft', () {
    SupportDraft draft({
      Map<String, Object> details = const {},
      Set<String> skipped = const {},
    }) => SupportDraft(
      requestId: 'r1',
      topic: _desk.topics.first,
      details: details,
      skipped: skipped,
    );

    test('asks the quick questions one by one, not a skipped one', () {
      expect(draft().next(_desk)?.key, 'device');
      expect(draft(details: {'device': 'ios'}).next(_desk)?.key, 'network');
      expect(
        draft(
          details: {'device': 'ios'},
          skipped: {'network', 'problem'},
        ).next(_desk),
        isNull,
      );
    });

    test('asks for a payment only when there is one', () {
      final paid = SupportDesk.fromJson(
        deskJson(
          payments: [
            {'id': 12, 'amount': 5, 'currency': 'EUR', 'createdAt': '$at'},
          ],
        ),
      );
      SupportDraft about(SupportDesk desk) =>
          SupportDraft(requestId: 'r1', topic: desk.topics[1]);
      expect(about(_desk).next(_desk), isNull);
      expect(about(paid).next(paid)?.key, 'paymentId');
      expect(paid.recent['paymentId']!.single.what, '5 EUR');
    });

    test('is ready to send once it says something', () {
      SupportStep step(String text) => SupportDraft(
        requestId: 'r1',
        message: text,
      ).step(min: minQuestionLength);
      expect(step(''), SupportStep.write);
      expect(step('  hello    '), SupportStep.write);
      expect(step('It stopped connecting today'), SupportStep.send);
    });
  });

  group('whose turn it is', () {
    test('without the form the chat stays an open conversation', () {
      expect(_turn(chatOf([]), desk: SupportDesk.off), ChatTurn.open);
      final older = chatOf([
        question(1, 'VPN?'),
      ], ticket: _ticket(waits: false));
      expect(_turn(older), ChatTurn.open);
    });

    test('the form first, then waiting, then one more message', () {
      expect(_turn(chatOf([])), ChatTurn.ask);
      expect(_turn(chatOf([]), sending: true), ChatTurn.wait);
      expect(
        _turn(
          chatOf(
            [question(1, 'VPN?')],
            waiting: true,
            line: const ChatLine(position: 2, eta: Duration(minutes: 1)),
          ),
        ),
        ChatTurn.wait,
      );
      final answered = chatOf([question(1, 'VPN?'), reply(1)]);
      expect(_turn(answered), ChatTurn.followUp);
      expect(_turn(answered, writing: true), ChatTurn.followUp);
    });

    test('a settled question, or one from another day, offers a new one', () {
      final solved = chatOf([question(1, 'VPN?'), reply(1, solved: true)]);
      expect(_turn(solved), ChatTurn.done);
      expect(_turn(solved, writing: true), ChatTurn.ask);
      final answered = chatOf([question(1, 'VPN?'), reply(1)]);
      final later = at.add(const Duration(days: 1));
      expect(_turn(answered, now: later), ChatTurn.done);
    });

    test('on a ticket: support, then the person, then a new question', () {
      final chat = [question(1, 'VPN?'), reply(1)];
      expect(_turn(chatOf(chat, ticket: _ticket())), ChatTurn.ticketWait);
      final answered = chatOf(chat, ticket: _ticket(canReply: true));
      expect(_turn(answered), ChatTurn.ticketReply);
      expect(_turn(answered, sending: true), ChatTurn.ticketWait);
      final closed = chatOf([
        ...chat,
        TicketEntry(
          id: 't40',
          at: at,
          ticket: _ticket(status: 'closed'),
        ),
        StaffEntry(id: 'm2', at: at, text: 'Done.'),
      ]);
      expect(_turn(closed), ChatTurn.done);
    });

    test('a ticket from the website counts, unless the chat shows it', () {
      final web = SupportDesk.fromJson(deskJson(ticket: webTicket()));
      expect(_turn(chatOf([]), desk: web), ChatTurn.ticketWait);
      expect(otherTicketEntries(chatOf([]), web), hasLength(2));
      final shown = chatOf([
        TicketEntry(
          id: 't71',
          at: at,
          ticket: const ChatTicket(id: 71, title: 'VPN', status: 'closed'),
        ),
      ]);
      expect(otherTicketEntries(shown, web), isEmpty);
      expect(_turn(shown, desk: web), ChatTurn.done);
    });
  });
}
