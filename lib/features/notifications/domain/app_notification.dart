/// A message the Defyx team sent to every install from the admin panel.
///
/// It arrives in api.json `notifications` (written by market-backend
/// `src/app-notification`), in English with other languages under
/// `translate`, like tips.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.sentAt,
    required this.expiresAt,
    this.url,
  });

  final String id;
  final String title;
  final String body;
  final String? url;
  final DateTime sentAt;
  final DateTime expiresAt;

  bool isLiveAt(DateTime now) => expiresAt.isAfter(now);

  /// The entry in [language], or null when it lacks an id, text or times.
  static AppNotification? fromJson(Object? json, String language) {
    if (json is! Map) return null;
    final id = json['id'];
    final sentAt = DateTime.tryParse('${json['sentAt']}');
    final expiresAt = DateTime.tryParse('${json['expiresAt']}');
    final text = _translated(json['translate'], language);
    final title = text?.$1 ?? json['title'];
    final body = text?.$2 ?? json['body'];
    if (id is! String || id.isEmpty) return null;
    if (title is! String || body is! String || body.isEmpty) return null;
    if (sentAt == null || expiresAt == null) return null;
    final url = json['url'];
    return AppNotification(
      id: id,
      title: title,
      body: body,
      url: url is String && url.isNotEmpty ? url : null,
      sentAt: sentAt,
      expiresAt: expiresAt,
    );
  }

  /// Every readable entry of [json]; a bad entry never drops the others.
  static List<AppNotification> listFrom(Object? json, String language) => [
    if (json is List)
      for (final entry in json)
        if (fromJson(entry, language) case final AppNotification n) n,
  ];

  /// Title and body in [language] when both are there. `translate` can come
  /// as a list when empty (defyxAPI's PHP builder), so anything but a map
  /// means no translation.
  static (String, String)? _translated(Object? translate, String language) {
    if (translate is! Map) return null;
    final text = translate[language];
    if (text is! Map) return null;
    final title = text['title'];
    final body = text['body'];
    return title is String && body is String && body.isNotEmpty
        ? (title, body)
        : null;
  }
}
