import 'dart:convert';
import 'dart:math' show max;

/// What one run of the VPN core counted of its connections, in bytes. The
/// sums begin at zero with every run and only grow. No address, app or
/// server is in them.
class DataUse {
  const DataUse({
    required this.since,
    this.appsDown = 0,
    this.appsUp = 0,
    this.ownDown,
    this.until,
  });

  /// When the run began, in Unix milliseconds: what tells it from another.
  final int since;

  /// What the apps received and what they sent.
  final int appsDown;
  final int appsUp;

  /// What came in and no app got, at least; null while nothing is known.
  final int? ownDown;

  /// When the run was last asked, for one that has ended since, and on iPhone
  /// and Mac for the running one too; else null.
  final DateTime? until;

  /// Received and sent together.
  int get apps => appsDown + appsUp;

  /// This run with each sum no less than in [other], its sums at another
  /// time.
  DataUse atLeast(DataUse other) => DataUse(
    since: since,
    appsDown: max(appsDown, other.appsDown),
    appsUp: max(appsUp, other.appsUp),
    ownDown: ownDown == null && other.ownDown == null
        ? null
        : max(ownDown ?? 0, other.ownDown ?? 0),
  );

  /// The runs in the platform's answer: one as JSON, or a list of them.
  /// Empty for anything else, as from a core too old to count.
  static List<DataUse> parse(Object? raw) {
    if (raw is! String || raw.isEmpty) return const [];
    try {
      final json = jsonDecode(raw);
      return [
        for (final run in json is List ? json : [json]) ?_run(run),
      ];
    } on FormatException {
      return const [];
    }
  }

  static DataUse? _run(Object? json) {
    if (json is! Map) return null;
    final map = json;
    int? number(String key) => switch (map[key]) {
      final num value => max(0, value.toInt()),
      _ => null,
    };
    final since = number('since');
    if (since == null) return null;
    final until = number('until');
    return DataUse(
      since: since,
      appsDown: number('appsDown') ?? 0,
      appsUp: number('appsUp') ?? 0,
      ownDown: number('ownDown'),
      until: until == null ? null : DateTime.fromMillisecondsSinceEpoch(until),
    );
  }

  Map<String, Object?> toJson() => {
    'since': since,
    'appsDown': appsDown,
    'appsUp': appsUp,
    'ownDown': ownDown,
    if (until != null) 'until': until!.millisecondsSinceEpoch,
  };
}
