/// One day for the Insights screen: the protected time, how it split over
/// connection methods and exit countries, and how much data went through. No
/// times of day, no addresses, no servers: only country codes, method names
/// and sums.
class DayUsage {
  const DayUsage({
    required this.day,
    this.protectedSeconds = 0,
    this.methods = const {},
    this.exits = const {},
    this.appsDown = 0,
    this.appsUp = 0,
    this.ownBytes = 0,
  });

  /// The day as `yyyy-mm-dd`, in local time.
  final String day;
  final int protectedSeconds;

  /// Seconds protected per connection method group.
  final Map<String, int> methods;

  /// Seconds protected per exit country code.
  final Map<String, int> exits;

  /// What the apps received and what they sent, and what Defyx needed for
  /// itself, at least: 0 also where that isn't known.
  final int appsDown;
  final int appsUp;
  final int ownBytes;

  int get appsBytes => appsDown + appsUp;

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
        appsDown: appsDown,
        appsUp: appsUp,
        ownBytes: ownBytes,
      );

  DayUsage addData({int down = 0, int up = 0, int own = 0}) => DayUsage(
    day: day,
    protectedSeconds: protectedSeconds,
    methods: methods,
    exits: exits,
    appsDown: appsDown + down,
    appsUp: appsUp + up,
    ownBytes: ownBytes + own,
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
    'a': appsDown,
    'u': appsUp,
    'o': ownBytes,
  };

  /// Null for an entry that isn't a day, so one bad entry drops alone.
  /// Reads the first version too, whose per-method counts it drops.
  static DayUsage? fromJson(Object? json) {
    if (json is! Map || json['d'] is! String) return null;
    int number(String key) => switch (json[key]) {
      final int value => value,
      _ => 0,
    };
    return DayUsage(
      day: json['d'] as String,
      protectedSeconds: number('p'),
      methods: _seconds(json['m']),
      exits: _seconds(json['x']),
      appsDown: number('a'),
      appsUp: number('u'),
      ownBytes: number('o'),
    );
  }

  static Map<String, int> _seconds(Object? raw) => {
    if (raw is Map)
      for (final MapEntry(:key, :value) in raw.entries)
        if (key is String && value is int) key: value,
  };
}
