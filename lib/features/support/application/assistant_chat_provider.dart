import 'dart:async';
import 'dart:math';

import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/features/premium/application/premium_api_provider.dart';
import 'package:defyx_vpn/features/premium/application/session_dio.dart';
import 'package:defyx_vpn/features/premium/application/session_tokens_provider.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_preferences_provider.dart';
import 'package:defyx_vpn/features/support/application/chat_poll.dart';
import 'package:defyx_vpn/features/support/application/chat_view.dart';
import 'package:defyx_vpn/features/support/application/ticket_settings_provider.dart';
import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/data/chat_device_reader.dart';
import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:defyx_vpn/features/support/domain/log_cleaner.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// This device as the chat tells the assistant, read once per run.
final chatDeviceProvider = FutureProvider<ChatDevice>((_) => readChatDevice());

/// A client for the signed-in customer's support requests; null while nobody
/// is signed in. Rebuilt with the premium service, which signing in or out
/// renews; its requests take the session's access token, kept fresh, as the
/// service's do.
final supportClientProvider = FutureProvider.autoDispose<Dio?>((ref) async {
  final service = await ref.watch(premiumApiServiceProvider.future);
  final tokens = ref.read(sessionTokensProvider);
  if ((await tokens.accessToken()).isEmpty) return null;
  return sessionDio(HttpAssistantChatApi.options(service.baseUrl), tokens);
});

/// The chat API for the signed-in customer; null while nobody is signed in.
final assistantChatApiProvider = FutureProvider.autoDispose<AssistantChatApi?>((
  ref,
) async {
  final client = await ref.watch(supportClientProvider.future);
  if (client == null) return null;
  final device = await ref.watch(chatDeviceProvider.future);
  return HttpAssistantChatApi(client, device: device);
});

/// Null while nobody is signed in: the screen signs in the device's guest.
final assistantChatProvider =
    AsyncNotifierProvider.autoDispose<AssistantChatNotifier, ChatView?>(
      AssistantChatNotifier.new,
    );

/// Loads the chat, keeps it fresh while the screen is open, and sends.
class AssistantChatNotifier extends AutoDisposeAsyncNotifier<ChatView?> {
  Timer? _poll;
  AssistantChatApi? _api;

  /// False once the chat is closed: an answer still on its way then changes
  /// nothing here, but the message was sent.
  var _live = true;

  @override
  Future<ChatView?> build() async {
    _live = true;
    ref.onDispose(() {
      _live = false;
      _poll?.cancel();
    });
    // Loads what the user turned off before anything can be sent.
    ref.read(assistantPreferencesProvider);
    final api = await ref.watch(assistantChatApiProvider.future);
    _api = api;
    if (api == null) return null;
    final chat = await api.load();
    _schedule(chat);
    return ChatView(chat: chat);
  }

  /// Sends [text]; returns why it failed, or null. A message refused because
  /// the chat was switched off meanwhile turns the chat off. [requestId]:
  /// the same when a message is sent again; [form]: what was picked first.
  Future<ApiException?> send(
    String text, {
    String? requestId,
    ChatForm? form,
  }) async {
    final api = _api;
    final view = state.value;
    final message = text.trim();
    if (api == null || view == null || message.isEmpty) return null;
    _update((v) => v.copyWith(outbox: [...v.outbox, message]));
    try {
      final chat = await api.send(
        requestId ?? newRequestId(),
        message,
        preferences: ref.read(assistantPreferencesProvider),
        form: form,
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

  /// Whether a ticket carries the app's settings: unless the user turned
  /// "Share account & device info" off.
  bool get sharesSettings =>
      ref.read(assistantPreferencesProvider).shareDetails;

  /// The app's settings go along when [sharesSettings]. With [attachLogs],
  /// its logs do too, cleaned on the device.
  /// [waits]: the ticket follows the support form's turns.
  Future<ApiException?> openTicket(
    int? messageId, {
    bool attachLogs = false,
    bool waits = false,
  }) {
    final logs = attachLogs ? cleanLogs(Log().getLogs()) : null;
    final readSettings = sharesSettings
        ? ref.read(ticketSettingsProvider)
        : null;
    return _act(
      (api) async => api.openTicket(
        messageId,
        logs: logs,
        settings: await readSettings?.call(),
        waits: waits,
      ),
    );
  }

  /// Reads the chat again now, after something else changed it.
  Future<ApiException?> refresh() => _act((api) => api.load());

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
    if (!_live || !chat.enabled) return;
    _poll = Timer(chatPollAfter(chat), () async {
      final api = _api;
      if (api == null) return;
      try {
        final fresh = await api.load();
        _update((v) => v.copyWith(chat: fresh));
        _schedule(fresh);
      } on ApiException {
        if (_live) _schedule(state.value?.chat ?? chat);
      }
    });
  }

  void _update(ChatView Function(ChatView view) change) {
    if (!_live) return;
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
String newRequestId() =>
    '${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(1 << 32)}';
