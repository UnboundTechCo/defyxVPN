/// One day's protected time for the Insights screen: the total, and how it
/// split over connection methods and exit countries. No times of day, no
/// addresses, no servers: only country codes and method names.
class DayUsage {
  const DayUsage({
    required this.day,
    this.protectedSeconds = 0,
    this.methods = const {},
    this.exits = const {},
  });

  /// The day as `yyyy-mm-dd`, in local time.
  final String day;
  final int protectedSeconds;

  /// Seconds protected per connection method group.
  final Map<String, int> methods;

  /// Seconds protected per exit country code.
  final Map<String, int> exits;

  static String keyOf(DateTime time) =>
      '${time.year.toString().padLeft(4, '0')}-'
      '${time.month.toString().padLeft(2, '0')}-'
      '${time.day.toString().padLeft(2, '0')}';

  /// Adds [seconds] protected through [method] from [exit]; either may be
  /// empty when it isn't known, and then counts only in the total.
  DayUsage addProtected(int seconds, {String method = '', String exit = ''}) =>
      DayUsage(
        day: day,
        protectedSeconds: protectedSeconds + seconds,
        methods: _add(methods, method, seconds),
        exits: _add(exits, exit, seconds),
      );

  static Map<String, int> _add(Map<String, int> map, String key, int value) {
    if (key.isEmpty) return map;
    return {...map, key: (map[key] ?? 0) + value};
  }

  Map<String, Object> toJson() => {
    'd': day,
    'p': protectedSeconds,
    'm': methods,
    'x': exits,
  };

  /// Null for an entry that isn't a day, so one bad entry drops alone.
  /// Reads the first version too, whose per-method counts it drops.
  static DayUsage? fromJson(Object? json) {
    if (json is! Map || json['d'] is! String) return null;
    final protected = json['p'];
    return DayUsage(
      day: json['d'] as String,
      protectedSeconds: protected is int ? protected : 0,
      methods: _seconds(json['m']),
      exits: _seconds(json['x']),
    );
  }

  static Map<String, int> _seconds(Object? raw) => {
    if (raw is Map)
      for (final MapEntry(:key, :value) in raw.entries)
        if (key is String && value is int) key: value,
  };
}
