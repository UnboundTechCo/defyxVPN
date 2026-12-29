import 'dart:convert';
import 'dart:typed_data';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/data/support_desk_api.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_support_desk.dart';

/// Answers every request with [status] and [body], and keeps the requests.
class _Server implements HttpClientAdapter {
  _Server(this.body, {this.status = 200});

  final Object body;
  final int status;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _client(_Server server) =>
    Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = server;

void main() {
  test('reads and writes as the app', () async {
    final server = _Server(deskJson(ticket: webTicket()));
    final api = HttpSupportDeskApi(_client(server));
    expect((await api.load()).ticket?.ticket.id, 71);
    await api.write(71, 'The receipt is from May');
    await api.solved(71);

    expect(server.requests.map((r) => '${r.method} ${r.path}'), [
      'GET /support/desk',
      'POST /support/desk/tickets/71/messages',
      'POST /support/desk/tickets/71/solved',
    ]);
    expect(
      server.requests.map((r) => r.queryParameters['channel']),
      everyElement('app'),
    );
    expect(server.requests[1].data, {'message': 'The receipt is from May'});
  });

  test('a refusal carries its code', () async {
    final server = _Server({
      'code': 'WAIT_FOR_ANSWER',
      'message': 'Ticket #71 is with support',
    }, status: 409);
    await expectLater(
      HttpSupportDeskApi(_client(server)).write(71, 'hello?'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 409)
            .having((e) => e.code, 'code', 'WAIT_FOR_ANSWER'),
      ),
    );
  });

  test(
    'a question goes with what was picked, a ticket with its turns',
    () async {
      final server = _Server({'enabled': true, 'messages': []});
      final api = HttpAssistantChatApi(_client(server));
      await api.send(
        'r1',
        'It stopped connecting',
        form: const ChatForm(topic: 'connection', details: {'network': 'mci'}),
      );
      await api.openTicket(3, settings: 'Kill switch: on', waits: true);
      await api.openTicket(3);

      final [question, ticket, older] = server.requests;
      expect((question.data as Map)['form'], {
        'topic': 'connection',
        'details': {'network': 'mci'},
      });
      expect(ticket.data, {
        'messageId': 3,
        'settings': 'Kill switch: on',
        'waits': true,
      });
      expect(older.data, {'messageId': 3});
    },
  );
}
