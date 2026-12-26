import 'package:defyx_vpn/features/support/application/assistant_chat_provider.dart';
import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:defyx_vpn/features/support/domain/support_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the person has picked and written but not sent, while the app runs.
final supportDraftProvider =
    NotifierProvider<SupportDraftNotifier, SupportDraft>(
      SupportDraftNotifier.new,
    );

class SupportDraftNotifier extends Notifier<SupportDraft> {
  @override
  SupportDraft build() => SupportDraft(requestId: newRequestId());

  String get requestId => state.requestId;

  /// "New question" or "I forgot something".
  void startWriting() => state = state.copyWith(writing: true);

  /// What they asked to write is settled; text they typed stays.
  void stopWriting() => state = state.copyWith(writing: false);

  /// Takes [topic]; its device question starts as [platform], when that is
  /// one of its options. Null for "unknown, or not shared".
  void pickTopic(DeskTopic topic, {String? platform}) {
    final knowsDevice = topic.fields.any(
      (field) =>
          field.key == 'device' &&
          field.options.any((option) => option.value == platform),
    );
    state = state.copyWith(
      topic: () => topic,
      details: {if (platform != null && knowsDevice) 'device': platform},
      skipped: const {},
    );
  }

  void dropTopic() => state = state.copyWith(
    topic: () => null,
    details: const {},
    skipped: const {},
  );

  void pick(String key, Object value) =>
      state = state.copyWith(details: {...state.details, key: value});

  /// Takes a pick back, so its question is asked again.
  void unpick(String key) =>
      state = state.copyWith(details: {...state.details}..remove(key));

  void skip(String key) =>
      state = state.copyWith(skipped: {...state.skipped, key});

  void write(String message) => state = state.copyWith(message: message);

  /// It was sent: the next one starts empty.
  void clear() => state = SupportDraft(requestId: newRequestId());
}
