import 'package:flutter/foundation.dart';

/// What the user chose under the Defyx Assistant chat. Both on by default;
/// the server and the assistant respect each (GDPR: minimisation, objection).
@immutable
class AssistantPreferences {
  const AssistantPreferences({this.shareDetails = true, this.training = true});

  /// Off: only the message goes to the assistant, no account and no device.
  final bool shareDetails;

  /// Off: the user objects to their chats improving the assistant.
  final bool training;

  AssistantPreferences copyWith({bool? shareDetails, bool? training}) =>
      AssistantPreferences(
        shareDetails: shareDetails ?? this.shareDetails,
        training: training ?? this.training,
      );

  @override
  bool operator ==(Object other) =>
      other is AssistantPreferences &&
      other.shareDetails == shareDetails &&
      other.training == training;

  @override
  int get hashCode => Object.hash(shareDetails, training);
}
