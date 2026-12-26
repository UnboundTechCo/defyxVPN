import 'dart:async';

import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/application/chat_poll.dart';
import 'package:defyx_vpn/features/support/data/support_desk_api.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The support form's API; null while nobody is signed in.
final supportDeskApiProvider = FutureProvider.autoDispose<SupportDeskApi?>((
  ref,
) async {
  final client = await ref.watch(supportClientProvider.future);
  return client == null ? null : HttpSupportDeskApi(client);
});

/// The support form and the person's open ticket. [SupportDesk.off] when it
/// can't be read: the chat works without it, as it did before the form.
final supportDeskProvider =
    AsyncNotifierProvider.autoDispose<SupportDeskNotifier, SupportDesk>(
      SupportDeskNotifier.new,
    );

class SupportDeskNotifier extends AutoDisposeAsyncNotifier<SupportDesk> {
  /// How long the chat waits for the form before it opens without it.
  static const _patience = Duration(seconds: 8);

  Timer? _poll;
  SupportDeskApi? _api;
  var _live = true;

  @override
  Future<SupportDesk> build() async {
    _live = true;
    ref.onDispose(() {
      _live = false;
      _poll?.cancel();
    });
    try {
      final api = await ref.watch(supportDeskApiProvider.future);
      _api = api;
      if (api == null) return SupportDesk.off;
      return _watched(await api.load().timeout(_patience));
    } catch (_) {
      return SupportDesk.off;
    }
  }

  /// Writes on the open ticket; returns why it failed, or null.
  Future<ApiException?> write(int ticketId, String message) =>
      _ask((api) => api.write(ticketId, message.trim()));

  /// Closes the ticket support answered.
  Future<ApiException?> solved(int ticketId) =>
      _ask((api) => api.solved(ticketId));

  /// Reads the desk again now, e.g. once a ticket turned out to be open.
  Future<ApiException?> refresh() => _ask((api) => api.load());

  Future<ApiException?> _ask(
    Future<SupportDesk> Function(SupportDeskApi api) request,
  ) async {
    final api = _api;
    if (api == null) return const ApiException('');
    try {
      _show(await request(api));
      return null;
    } on ApiException catch (error) {
      return error;
    }
  }

  void _show(SupportDesk desk) {
    if (_live) state = AsyncData(_watched(desk));
  }

  /// [desk], read again after a while when support may answer its ticket.
  SupportDesk _watched(SupportDesk desk) {
    _poll?.cancel();
    if (_live && desk.ticket != null) {
      _poll = Timer(idlePoll, () async {
        if (await refresh() != null && _live) _watched(desk);
      });
    }
    return desk;
  }
}
