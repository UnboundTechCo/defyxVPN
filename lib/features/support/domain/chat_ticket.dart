/// An open ticket of the person, as the chat needs it.
class ChatTicket {
  const ChatTicket({
    required this.id,
    required this.title,
    required this.status,
    this.waits = false,
    this.canAddDetails = false,
    this.canReply = true,
  });

  final int id;
  final String title;

  /// in_progress, answered or closed.
  final String status;

  /// It follows the support form's turns: the person writes once, then waits
  /// for support's answer. False: an open conversation, as before the form.
  final bool waits;

  /// "I forgot something" is still there: once until support answers.
  final bool canAddDetails;

  /// Support answered: the person may write once, then waits again.
  final bool canReply;

  factory ChatTicket.fromJson(Map<String, dynamic> json, {bool? waits}) =>
      ChatTicket(
        id: _int(json['id'] ?? json['ticketId']),
        title: _text(json['title']),
        status: _text(json['status']),
        waits: waits ?? json['waits'] == true,
        canAddDetails: json['canAddDetails'] == true,
        canReply: json['canReply'] != false,
      );
}

String _text(Object? value) => value is String ? value : '';

int _int(Object? value) => value is int ? value : int.tryParse('$value') ?? 0;
