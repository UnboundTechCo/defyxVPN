import 'package:defyx_vpn/features/home/data/models/hint.dart';

/// How long `after_failure` tips come first after a failed connection.
const tipFailureWindow = Duration(minutes: 10);

/// What the phone knows when it chooses tips (R2 in market-backend
/// docs/growth/RECOMMENDATIONS_PLAN.md). Nothing of it leaves the phone.
class TipContext {
  const TipContext({
    required this.platform,
    required this.language,
    this.lastFailure,
    required this.now,
  });

  /// `android`, `ios`, `macos`, `windows` or `linux`.
  final String platform;

  /// The app's language code, such as `fa`.
  final String language;

  /// When a connection last failed, if it did while the app ran.
  final DateTime? lastFailure;
  final DateTime now;

  bool get recentFailure =>
      lastFailure != null && now.difference(lastFailure!) < tipFailureWindow;
}

/// Whether [tags] let a tip show in [context]:
/// - `platform:<os>` tags: only on one of these platforms;
/// - `lang:<code>` tags: only in one of these languages.
/// Unknown tags are ignored, so a newer tag never hides a tip.
bool tipFits(List<String>? tags, TipContext context) {
  if (tags == null || tags.isEmpty) return true;
  bool allows(String prefix, String value) {
    final listed = [
      for (final tag in tags)
        if (tag.startsWith(prefix)) tag.substring(prefix.length),
    ];
    return listed.isEmpty || listed.contains(value);
  }

  return allows('platform:', context.platform) &&
      allows('lang:', context.language);
}

/// The tips that fit [context], in their order, except that `after_failure`
/// tips come first for a while after a failed connection.
List<Hint> chooseTips(List<Hint> hints, TipContext context) {
  final fitting = [
    for (final hint in hints)
      if (tipFits(hint.tags, context)) hint,
  ];
  if (!context.recentFailure) return fitting;
  bool helps(Hint hint) => hint.tags?.contains('after_failure') ?? false;
  return [...fitting.where(helps), ...fitting.where((h) => !helps(h))];
}
