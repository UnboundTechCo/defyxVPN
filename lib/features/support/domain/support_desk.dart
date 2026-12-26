import 'package:defyx_vpn/features/support/domain/assistant_chat.dart';

/// The support form as the market backend describes it (GET /support/desk,
/// docs/SUPPORT_FORM.md there): its questions with their labels in every
/// language, what the person can pick from, and their open ticket. A new
/// topic or option needs no app release.
class SupportDesk {
  const SupportDesk({
    required this.enabled,
    this.topics = const [],
    this.recent = const {},
    this.ticket,
  });

  /// No form: switched off, or a server from before it. The chat stays the
  /// open conversation it was.
  static const off = SupportDesk(enabled: false);

  final bool enabled;
  final List<DeskTopic> topics;

  /// The person's own payments and orders, newest first, under the key of
  /// the question that asks for one.
  final Map<String, List<DeskRecent>> recent;

  /// Their open support ticket, whichever client it was sent from.
  final DeskTicket? ticket;

  factory SupportDesk.fromJson(Map<String, dynamic> json) {
    final topics = _maps(json['topics']).map(DeskTopic.fromJson).toList();
    if (json['enabled'] != true || topics.isEmpty) return off;
    final recent = json['recent'];
    final ticket = json['ticket'];
    return SupportDesk(
      enabled: true,
      topics: topics,
      recent: recent is Map<String, dynamic>
          ? {
              'paymentId': _recent(recent['payments']),
              'orderId': _recent(recent['orders']),
            }
          : const {},
      ticket: ticket is Map<String, dynamic>
          ? DeskTicket.fromJson(ticket)
          : null,
    );
  }

  /// As many payments or orders as can be taken in at a glance.
  static const _maxRecent = 5;

  static List<DeskRecent> _recent(Object? json) =>
      _maps(json).map(DeskRecent.fromJson).take(_maxRecent).toList();
}

/// A label in every language of the form: en, fa, ru, de and ch.
class DeskLabel {
  const DeskLabel(this._texts);

  final Map<String, String> _texts;

  /// The text in the app's language [code]; the form calls Chinese "ch".
  String of(String code) =>
      _texts[code == 'zh' ? 'ch' : code] ?? _texts['en'] ?? '';

  factory DeskLabel.fromJson(Object? json) => DeskLabel({
    if (json is Map<String, dynamic>)
      for (final MapEntry(:key, :value) in json.entries)
        if (value is String) key: value,
  });
}

/// What a question is about, with the quick questions it asks.
class DeskTopic {
  const DeskTopic({
    required this.value,
    required this.label,
    this.fields = const [],
  });

  final String value;
  final DeskLabel label;
  final List<DeskField> fields;

  factory DeskTopic.fromJson(Map<String, dynamic> json) => DeskTopic(
    value: '${json['value']}',
    label: DeskLabel.fromJson(json['label']),
    fields: _maps(json['fields']).map(DeskField.fromJson).toList(),
  );
}

/// A quick question: [options] to pick from, or one of the person's own
/// payments or orders ([SupportDesk.recent]) when it has none.
class DeskField {
  const DeskField({
    required this.key,
    required this.label,
    this.options = const [],
  });

  final String key;
  final DeskLabel label;
  final List<DeskOption> options;

  factory DeskField.fromJson(Map<String, dynamic> json) => DeskField(
    key: '${json['key']}',
    label: DeskLabel.fromJson(json['label']),
    options: [
      for (final option in _maps(json['options']))
        DeskOption('${option['value']}', DeskLabel.fromJson(option['label'])),
    ],
  );
}

class DeskOption {
  const DeskOption(this.value, this.label);

  final String value;
  final DeskLabel label;
}

/// One of the person's payments ([what]: "12 EUR") or orders ("1 month").
class DeskRecent {
  const DeskRecent({required this.id, required this.what, required this.at});

  final int id;
  final String what;
  final DateTime? at;

  factory DeskRecent.fromJson(Map<String, dynamic> json) => DeskRecent(
    id: json['id'] is int ? json['id'] as int : 0,
    what: json['plan'] is String
        ? json['plan'] as String
        : [json['amount'], json['currency']].nonNulls.join(' '),
    at: DateTime.tryParse('${json['createdAt']}'),
  );
}

/// The open ticket with its messages, as entries the chat can show.
class DeskTicket {
  const DeskTicket({required this.ticket, required this.entries});

  final ChatTicket ticket;
  final List<ChatEntry> entries;

  factory DeskTicket.fromJson(Map<String, dynamic> json) {
    final ticket = ChatTicket.fromJson(json, waits: true);
    return DeskTicket(
      ticket: ticket,
      entries: [
        TicketEntry(
          id: 't${ticket.id}',
          at: _date(json['createdAt']),
          ticket: ticket,
        ),
        for (final message in _maps(json['messages'])) _message(message),
      ],
    );
  }

  static ChatEntry _message(Map<String, dynamic> json) {
    final (id, at, text) = (
      'm${json['id']}',
      _date(json['at']),
      '${json['text']}',
    );
    return json['author'] == 'support'
        ? StaffEntry(id: id, at: at, text: text)
        : UserEntry(id: id, at: at, text: text);
  }
}

DateTime _date(Object? value) => DateTime.tryParse('$value') ?? DateTime(2000);

Iterable<Map<String, dynamic>> _maps(Object? json) =>
    json is List ? json.whereType<Map<String, dynamic>>() : const [];
