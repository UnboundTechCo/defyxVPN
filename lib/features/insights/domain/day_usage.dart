/// One day's totals for the Insights screen. Only totals: no times of day
/// and no countries, so a phone searched later shows little.
class DayUsage {
  const DayUsage({
    required this.day,
    this.protectedSeconds = 0,
    this.attempts = 0,
    this.successes = 0,
    this.connectSeconds = 0,
    this.methods = const {},
  });

  /// The day as `yyyy-mm-dd`, in local time.
  final String day;
  final int protectedSeconds;

  /// Connect attempts that ended connected or failed (cancels don't count).
  final int attempts;
  final int successes;

  /// How long the successful attempts took, added up.
  final int connectSeconds;

  /// Per connection method group: [attempts, successes].
  final Map<String, List<int>> methods;

  static String keyOf(DateTime time) =>
      '${time.year.toString().padLeft(4, '0')}-'
      '${time.month.toString().padLeft(2, '0')}-'
      '${time.day.toString().padLeft(2, '0')}';

  DayUsage addProtected(int seconds) => _copy(protectedSeconds: seconds);

  /// Counts an attempt that [connected] (in [seconds]) or failed, for
  /// [method] when it is known.
  DayUsage addAttempt({
    required bool connected,
    required String method,
    int seconds = 0,
  }) {
    final next = {
      for (final e in methods.entries) e.key: [...e.value],
    };
    if (method.isNotEmpty) {
      final counts = next.putIfAbsent(method, () => [0, 0]);
      counts[0]++;
      if (connected) counts[1]++;
    }
    return _copy(
      attempts: 1,
      successes: connected ? 1 : 0,
      connectSeconds: connected ? seconds : 0,
      methods: next,
    );
  }

  DayUsage _copy({
    int protectedSeconds = 0,
    int attempts = 0,
    int successes = 0,
    int connectSeconds = 0,
    Map<String, List<int>>? methods,
  }) => DayUsage(
    day: day,
    protectedSeconds: this.protectedSeconds + protectedSeconds,
    attempts: this.attempts + attempts,
    successes: this.successes + successes,
    connectSeconds: this.connectSeconds + connectSeconds,
    methods: methods ?? this.methods,
  );

  Map<String, Object> toJson() => {
    'd': day,
    'p': protectedSeconds,
    'a': attempts,
    's': successes,
    'c': connectSeconds,
    'm': methods,
  };

  /// Null for an entry that isn't a day, so one bad entry drops alone.
  static DayUsage? fromJson(Object? json) {
    if (json is! Map || json['d'] is! String) return null;
    int number(String key) => json[key] is int ? json[key] as int : 0;
    final methods = <String, List<int>>{};
    final raw = json['m'];
    if (raw is Map) {
      for (final MapEntry(:key, :value) in raw.entries) {
        if (key is String && value is List && value.length == 2) {
          final counts = value.whereType<int>().toList();
          if (counts.length == 2) methods[key] = counts;
        }
      }
    }
    return DayUsage(
      day: json['d'] as String,
      protectedSeconds: number('p'),
      attempts: number('a'),
      successes: number('s'),
      connectSeconds: number('c'),
      methods: methods,
    );
  }
}
