/// One finished VPN connection, as the Insights screen counts it. Kept on
/// the device only: never sent anywhere.
class UsageSession {
  const UsageSession({
    required this.start,
    required this.duration,
    required this.protocol,
    required this.location,
  });

  /// When the connection came up.
  final DateTime start;
  final Duration duration;

  /// The connection method's group, upper case (`XRAY`, `WARP`, ...), or
  /// empty when unknown.
  final String protocol;

  /// The exit country's ISO code, lower case (`de`), or empty when unknown.
  final String location;

  Map<String, Object> toJson() => {
    's': start.millisecondsSinceEpoch,
    'd': duration.inSeconds,
    'p': protocol,
    'l': location,
  };

  /// Null for an entry that isn't a session, so one bad entry drops alone.
  static UsageSession? fromJson(Object? json) {
    if (json is! Map) return null;
    final start = json['s'];
    final seconds = json['d'];
    if (start is! int || seconds is! int || seconds < 0) return null;
    return UsageSession(
      start: DateTime.fromMillisecondsSinceEpoch(start),
      duration: Duration(seconds: seconds),
      protocol: json['p'] is String ? json['p'] as String : '',
      location: json['l'] is String ? json['l'] as String : '',
    );
  }
}
