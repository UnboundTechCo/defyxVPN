import 'package:defyx_vpn/features/home/domain/hint.dart';

/// How long `after_failure` tips come first after a failed connection.
const tipFailureWindow = Duration(minutes: 10);

/// What the phone knows when it chooses tips (R2 in market-backend
/// docs/growth/RECOMMENDATIONS_PLAN.md). Nothing of it leaves the phone.
class TipContext {
  const TipContext({
    required this.platform,
    this.build,
    required this.language,
    this.lastFailure,
    required this.now,
  });

  /// `android`, `ios`, `macos`, `windows` or `linux`.
  final String platform;

  /// The app's build number (`app_build.dart`), null when unknown.
  final int? build;

  /// The app's language code, such as `fa`.
  final String language;

  /// When a connection last failed, if it did while the app ran.
  final DateTime? lastFailure;
  final DateTime now;

  bool get recentFailure =>
      lastFailure != null && now.difference(lastFailure!) < tipFailureWindow;
}

/// Whether [hint] may show in [context]: it hasn't ended, and its audience
/// and tags allow it. Tags:
/// - `platform:<os>`: only on one of these platforms (without an audience,
///   which then says so itself);
/// - `lang:<code>`: only in one of these languages.
/// Unknown tags are ignored, so a newer tag never hides a tip.
bool tipFits(Hint hint, TipContext context) {
  if (!(hint.until?.isAfter(context.now) ?? true)) return false;
  bool allows(String prefix, String value) {
    final listed = [
      for (final tag in hint.tags ?? const <String>[])
        if (tag.startsWith(prefix)) tag.substring(prefix.length),
    ];
    return listed.isEmpty || listed.contains(value);
  }

  final reached =
      hint.audience?.includes(
        platform: context.platform,
        build: context.build,
      ) ??
      allows('platform:', context.platform);
  return reached && allows('lang:', context.language);
}

/// The tips that fit [context], in their order, except that `after_failure`
/// tips come first for a while after a failed connection.
List<Hint> chooseTips(List<Hint> hints, TipContext context) {
  final fitting = [
    for (final hint in hints)
      if (tipFits(hint, context)) hint,
  ];
  if (!context.recentFailure) return fitting;
  bool helps(Hint hint) => hint.tags?.contains('after_failure') ?? false;
  return [...fitting.where(helps), ...fitting.where((h) => !helps(h))];
}
