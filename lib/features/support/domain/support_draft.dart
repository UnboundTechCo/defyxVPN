import 'package:defyx_vpn/features/support/domain/support_desk.dart';
import 'package:flutter/foundation.dart';

/// The shortest question the form sends: "hi" or "not working" alone only
/// makes someone ask back.
const minQuestionLength = 10;

/// Where the person is: writing, about to send, or waiting for the answer.
enum SupportStep { write, send, wait }

/// What the person picked in the form, as it goes with their question.
@immutable
class ChatForm {
  const ChatForm({required this.topic, this.details = const {}});

  final String topic;

  /// The picks by their question's key: `{device: android, paymentId: 12}`.
  final Map<String, Object> details;

  Map<String, Object> toJson() => {'topic': topic, 'details': details};
}

/// What the person has picked and written but not sent. Kept while the app
/// runs, so closing the chat by accident loses nothing.
@immutable
class SupportDraft {
  const SupportDraft({
    required this.requestId,
    this.writing = false,
    this.topic,
    this.details = const {},
    this.skipped = const {},
    this.message = '',
  });

  /// The question's id, the same when it is sent again after a failure, so
  /// the server stores it once.
  final String requestId;

  /// They asked to write where the chat shows no field by itself: "New
  /// question" or "I forgot something".
  final bool writing;
  final DeskTopic? topic;
  final Map<String, Object> details;

  /// Quick questions they passed over.
  final Set<String> skipped;
  final String message;

  /// They are writing, or left text unsent.
  bool get open => writing || message.trim().isNotEmpty;

  ChatForm? get form => switch (topic) {
    null => null,
    final topic => ChatForm(topic: topic.value, details: details),
  };

  /// The next quick question of the topic, or null once all are answered or
  /// skipped. One with nothing to pick from (no payments yet) isn't asked.
  DeskField? next(SupportDesk desk) => topic?.fields
      .where(
        (field) =>
            !details.containsKey(field.key) &&
            !skipped.contains(field.key) &&
            (field.options.isNotEmpty ||
                desk.recent[field.key]?.isNotEmpty == true),
      )
      .firstOrNull;

  /// Writing comes first; sending, once there are [min] characters to send.
  SupportStep step({int min = 1}) =>
      isLongEnough(min) ? SupportStep.send : SupportStep.write;

  bool isLongEnough(int min) => message.trim().length >= min;

  SupportDraft copyWith({
    bool? writing,
    DeskTopic? Function()? topic,
    Map<String, Object>? details,
    Set<String>? skipped,
    String? message,
  }) => SupportDraft(
    requestId: requestId,
    writing: writing ?? this.writing,
    topic: topic == null ? this.topic : topic(),
    details: details ?? this.details,
    skipped: skipped ?? this.skipped,
    message: message ?? this.message,
  );
}
