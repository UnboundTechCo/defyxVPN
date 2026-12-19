import 'dart:async';

import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';

/// A tip swiped away sooner than this after it came on screen was skipped.
const tipSkipWindow = Duration(seconds: 3);

typedef TipEventLogger =
    void Function(String name, Map<String, String> parameters);

void _logToFirebase(String name, Map<String, String> parameters) => unawaited(
  FirebaseAnalyticsService().logEvent(name: name, parameters: parameters),
);

/// The tip box's events for the Growth Center's tip score (F1 in
/// market-backend docs/growth/RECOMMENDATIONS_PLAN.md):
/// - `tip_shown`: the tip came on screen;
/// - `tip_skipped`: the user swiped it away within [tipSkipWindow];
/// - `tip_liked`: the user liked it (the story's heart);
/// - `tip_muted`: the user asked not to see it again (the story's bell).
///
/// Each once per tip and day, with the tip's `campaign` and the app's
/// `language`; only tips the Growth Center published (with a campaign).
/// Sent through FirebaseAnalyticsService, so only with the user's consent.
/// No identifier is added: Firebase counts users by its own pseudo ID.
class TipEvents {
  TipEvents({TipEventLogger? log, DateTime Function()? clock})
    : _log = log ?? _logToFirebase,
      _clock = clock ?? DateTime.now;

  final TipEventLogger _log;
  final DateTime Function() _clock;
  final Set<String> _sentToday = {};
  String _day = '';
  String? _current;
  String? _language;
  DateTime? _since;

  /// [hint] is on screen now, in [language]. Calling again for the same
  /// tip changes nothing.
  void showing(Hint hint, String language) {
    final campaign = hint.campaign;
    if (campaign == _current && campaign != null) return;
    _current = campaign;
    _language = language;
    _since = _clock();
    if (campaign != null) _once('tip_shown', campaign, language);
  }

  /// The user swiped away the tip on screen. Call before [showing] the next.
  void swipedAway() {
    final campaign = _current;
    final since = _since;
    if (campaign == null || since == null) return;
    if (_clock().difference(since) < tipSkipWindow) {
      _once('tip_skipped', campaign, _language ?? '');
    }
  }

  /// The user liked the tip on screen.
  void liked() => _forCurrent('tip_liked');

  /// The user asked not to see the tip on screen again.
  void muted() => _forCurrent('tip_muted');

  void _forCurrent(String name) {
    final campaign = _current;
    if (campaign != null) _once(name, campaign, _language ?? '');
  }

  /// The tip box left the screen; the next tip shown counts again.
  void hidden() {
    _current = null;
    _since = null;
  }

  void _once(String name, String campaign, String language) {
    final now = _clock();
    final day = '${now.year}-${now.month}-${now.day}';
    if (day != _day) {
      _day = day;
      _sentToday.clear();
    }
    if (!_sentToday.add('$name:$campaign')) return;
    _log(name, {'campaign': _limit(campaign), 'language': language});
  }
}

/// Firebase keeps at most 100 characters of a value.
String _limit(String value) =>
    value.length > 100 ? value.substring(0, 100) : value;

/// Records that the tip [hint] opened [link], in the app's [language]
/// (counted as opened by the Growth Center's tip score, F1).
void logTipLinkOpened(Hint hint, String link, {String? language}) {
  // Firebase keeps at most 100 characters of a value.
  String limit(String value) =>
      value.length > 100 ? value.substring(0, 100) : value;
  unawaited(
    FirebaseAnalyticsService().logEvent(
      name: 'tips_link_opened',
      parameters: {
        'link': limit(link),
        if (hint.campaign != null) 'campaign': limit(hint.campaign!),
        if (language != null) 'language': language,
      },
    ),
  );
}
