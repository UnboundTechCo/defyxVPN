import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_assistant_chat.dart';

ProviderContainer _container(AssistantChatApi? api) {
  final container = ProviderContainer(
    overrides: [assistantChatApiProvider.overrideWith((ref) async => api)],
  );
  addTearDown(container.dispose);
  // Keeps the auto-dispose chat alive between reads.
  container.listen(assistantChatProvider, (_, _) {});
  return container;
}

void main() {
  test('nobody signed in: no chat yet', () async {
    final container = _container(null);
    expect(await container.read(assistantChatProvider.future), isNull);
  });

  test('a sent message waits in the outbox until the server has it', () async {
    final api = FakeAssistantChatApi(chatOf([]));
    api.afterSend = (text) => chatOf([question(1, text)], waiting: true);
    final container = _container(api);
    await container.read(assistantChatProvider.future);
    final chat = container.read(assistantChatProvider.notifier);

    final sending = chat.send('  How do I connect?  ');
    expect(container.read(assistantChatProvider).value!.outbox, [
      'How do I connect?',
    ]);
    expect(await sending, isNull);

    final view = container.read(assistantChatProvider).value!;
    expect(view.outbox, isEmpty);
    expect(view.chat.waiting, isTrue);
    expect(view.canSend, isFalse);
    expect(api.sent, ['How do I connect?']);
    expect(api.requestIds.single, isNotEmpty);
  });

  test('a refused message comes back; a switched-off chat turns off', () async {
    final api = FakeAssistantChatApi(chatOf([question(1, 'Hi'), reply(1)]));
    final container = _container(api);
    await container.read(assistantChatProvider.future);
    final chat = container.read(assistantChatProvider.notifier);

    api.sendError = const ApiException('Too many', statusCode: 429);
    expect((await chat.send('again'))?.statusCode, 429);
    var view = container.read(assistantChatProvider).value!;
    expect(view.outbox, isEmpty);
    expect(view.chat.enabled, isTrue);

    api.sendError = const ApiException('off', statusCode: 503);
    await chat.send('again');
    view = container.read(assistantChatProvider).value!;
    expect(view.chat.enabled, isFalse);
  });

  test('"Solved" and "Not solved" reach the server', () async {
    final api = FakeAssistantChatApi(chatOf([question(1, 'Hi'), reply(1)]));
    final container = _container(api);
    await container.read(assistantChatProvider.future);
    final chat = container.read(assistantChatProvider.notifier);

    expect(await chat.markSolved(1), isNull);
    expect(await chat.openTicket(1), isNull);
    expect(api.solved, [1]);
    expect(api.tickets, [1]);
    expect(container.read(assistantChatProvider).value!.acting, isFalse);
  });

  test('request ids differ', () {
    expect(newRequestId(), isNot(newRequestId()));
    expect(newRequestId().length, lessThanOrEqualTo(64));
  });
}
