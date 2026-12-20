import 'dart:async';
import 'dart:math';

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/session_dio.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/data/chat_device_reader.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:defyx_vpn/features/support/domain/log_cleaner.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This device as the chat tells the assistant, read once per run.
final chatDeviceProvider = FutureProvider<ChatDevice>((_) => readChatDevice());

/// The chat API for the signed-in customer; null while nobody is signed in.
/// Rebuilt with the premium service, which signing in or out renews; its
/// requests take the session's access token, kept fresh, as the service's do.
final assistantChatApiProvider = FutureProvider.autoDispose<AssistantChatApi?>((
  ref,
) async {
  final service = await ref.watch(premiumApiServiceProvider.future);
  final tokens = ref.read(sessionTokensProvider);
  if ((await tokens.accessToken()).isEmpty) return null;
  final device = await ref.watch(chatDeviceProvider.future);
  return HttpAssistantChatApi(
    sessionDio(HttpAssistantChatApi.options(service.baseUrl), tokens),
    device: device,
  );
});

/// How often the open chat asks for news: soon while the assistant answers,
/// slower otherwise (a support team reply on a ticket).
const answerPoll = Duration(seconds: 3);
const idlePoll = Duration(seconds: 10);

/// The chat on screen, and the messages still on their way to the server.
@immutable
class ChatView {
  const ChatView({
    required this.chat,
    this.outbox = const [],
    this.acting = false,
  });

  final AssistantChat chat;

  /// Sent, not yet stored: shown as the user's messages, greyed.
  final List<String> outbox;

  /// A button's request (feedback, ticket) is under way.
  final bool acting;

  /// Whether a new message may go now: not while the assistant answers.
  bool get canSend => !chat.waiting && outbox.isEmpty;

  ChatView copyWith({
    AssistantChat? chat,
    List<String>? outbox,
    bool? acting,
  }) => ChatView(
    chat: chat ?? this.chat,
    outbox: outbox ?? this.outbox,
    acting: acting ?? this.acting,
  );
}

/// Null while nobody is signed in: the screen signs in the device's guest.
final assistantChatProvider =
    AsyncNotifierProvider.autoDispose<AssistantChatNotifier, ChatView?>(
      AssistantChatNotifier.new,
    );

/// Loads the chat, keeps it fresh while the screen is open, and sends.
class AssistantChatNotifier extends AutoDisposeAsyncNotifier<ChatView?> {
  Timer? _poll;
  AssistantChatApi? _api;

  @override
  Future<ChatView?> build() async {
    ref.onDispose(() => _poll?.cancel());
    final api = await ref.watch(assistantChatApiProvider.future);
    _api = api;
    if (api == null) return null;
    final chat = await api.load();
    _schedule(chat);
    return ChatView(chat: chat);
  }

  /// Sends [text]; returns why it failed, or null. A message refused because
  /// the chat was switched off meanwhile turns the chat off.
  Future<ApiException?> send(String text) async {
    final api = _api;
    final view = state.value;
    final message = text.trim();
    if (api == null || view == null || message.isEmpty) return null;
    _update((v) => v.copyWith(outbox: [...v.outbox, message]));
    try {
      final chat = await api.send(
        newRequestId(),
        message,
        preferences: ref.read(assistantPreferencesProvider),
      );
      _update(
        (v) => v.copyWith(chat: chat, outbox: _without(v.outbox, message)),
      );
      _schedule(chat);
      return null;
    } on ApiException catch (error) {
      _update(
        (v) => v.copyWith(
          outbox: _without(v.outbox, message),
          chat: error.statusCode == 503 ? AssistantChat.off : null,
        ),
      );
      return error;
    }
  }

  Future<ApiException?> markSolved(int messageId) =>
      _act((api) => api.feedback(messageId, solved: true));

  /// With [attachLogs], the app's logs go along, cleaned on the device.
  Future<ApiException?> openTicket(int? messageId, {bool attachLogs = false}) {
    final logs = attachLogs ? cleanLogs(Log().getLogs()) : null;
    return _act((api) => api.openTicket(messageId, logs: logs));
  }

  Future<ApiException?> _act(
    Future<AssistantChat> Function(AssistantChatApi api) request,
  ) async {
    final api = _api;
    if (api == null || state.value == null || state.value!.acting) return null;
    _update((v) => v.copyWith(acting: true));
    try {
      final chat = await request(api);
      _update((v) => v.copyWith(chat: chat, acting: false));
      _schedule(chat);
      return null;
    } on ApiException catch (error) {
      _update((v) => v.copyWith(acting: false));
      return error;
    }
  }

  /// The next silent reload. A failed one keeps what is shown.
  void _schedule(AssistantChat chat) {
    _poll?.cancel();
    if (!chat.enabled) return;
    _poll = Timer(chat.waiting ? answerPoll : idlePoll, () async {
      final api = _api;
      if (api == null) return;
      try {
        final fresh = await api.load();
        _update((v) => v.copyWith(chat: fresh));
        _schedule(fresh);
      } on ApiException {
        _schedule(state.value?.chat ?? chat);
      }
    });
  }

  void _update(ChatView Function(ChatView view) change) {
    final view = state.value;
    if (view != null) state = AsyncData(change(view));
  }

  static List<String> _without(List<String> outbox, String message) {
    final index = outbox.indexOf(message);
    return index < 0 ? outbox : ([...outbox]..removeAt(index));
  }
}

final _random = Random.secure();

/// A new id for a message, so a retried send is stored once.
@visibleForTesting
String newRequestId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
