import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/shared/global_vars.dart';
import 'package:defyx_vpn/shared/providers/connection_state_provider.dart'
    as conn;
import 'package:defyx_vpn/shared/services/app_integrity.dart';
import 'package:defyx_vpn/shared/services/telemetry_consent.dart';
import 'package:defyx_vpn/shared/tv/tv_support.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An anonymous count of the installs that use DefyxVPN, which Firebase
/// can't give: it only sees users who agree to share data, and the stores
/// don't see GitHub APKs, devices without Google Play or desktop.
///
/// Once a UTC day, the first time the VPN is connected, the app tells
/// DefyxVPN's servers (POST /analytics/app-usage) its platform, whether it's
/// a TV, its version, where it came from and whether usage statistics are
/// shared (on unless turned off in Settings), plus whether this is its first count this week, this
/// month and ever. No identifier, account or token goes with it, and only
/// while connected, so it leaves through the tunnel. The privacy notice says
/// so (privacyNoticeUsageCount).
class UsageCount {
  UsageCount._();

  static const dayKey = 'usage_count_day';
  static const weekKey = 'usage_count_week';
  static const monthKey = 'usage_count_month';

  /// `new` (installed with this version), `existing` (updated to it) or
  /// `counted` (its first count went out).
  static const installKey = 'usage_count_install';

  static const _platforms = {'android', 'ios', 'macos', 'windows', 'linux'};

  // A build type can only be right on these platforms. Builds that don't
  // set it keep the default (appStore), as Windows CI builds do.
  static const _channelPlatforms = {
    'googlePlay': {'android'},
    'appStore': {'ios', 'macos'},
    'testFlight': {'ios', 'macos'},
    'microsoftStore': {'windows'},
    'github': {'android', 'windows', 'linux', 'macos'},
  };

  static bool _sending = false;

  /// Whether counts may go out: not from debug builds, repackaged copies,
  /// builds without the API address, or a platform the server doesn't know.
  @visibleForTesting
  static bool Function() isEnabled = () =>
      !kDebugMode &&
      AppIntegrity.isOfficial &&
      _platforms.contains(Platform.operatingSystem) &&
      (dotenv.isInitialized ? dotenv.env['API_BASE_URL'] ?? '' : '').isNotEmpty;

  /// Sends a count; true when the server took it.
  @visibleForTesting
  static Future<bool> Function(Map<String, Object> body) send = _post;

  /// Once in main(), right after SharedPreferences loads and before anything
  /// writes to them: a fresh install has nothing stored yet, an update to
  /// this version does. Without this, every install updated to this version
  /// would count as new. Preferences that were lost (PreferencesLoader) are
  /// empty too, but that isn't a new install.
  static Future<void> recordInstallState(
    SharedPreferences? prefs, {
    bool settingsLost = false,
  }) async {
    if (prefs == null || prefs.containsKey(installKey)) return;
    try {
      await prefs.setString(
        installKey,
        prefs.getKeys().isEmpty && !settingsLost ? 'new' : 'existing',
      );
    } catch (e) {
      debugPrint('Failed to record the install state: $e');
    }
  }

  /// Once, from the app's initState.
  static void attach(WidgetRef ref) {
    ref.listenManual(conn.connectionStateProvider.select((s) => s.status), (
      _,
      status,
    ) {
      if (status == conn.ConnectionStatus.connected) countToday();
    }, fireImmediately: true);
  }

  /// Sends today's count unless it went out already. At most once a day: the
  /// day is marked before the count goes out, so a count the server took but
  /// whose answer never arrived (a timeout through the tunnel) isn't sent
  /// twice. A failed count is lost, not retried.
  @visibleForTesting
  static Future<void> countToday({DateTime? now}) async {
    if (_sending || !isEnabled()) return;
    _sending = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final due = pending(UsageCountState.from(prefs), now ?? DateTime.now());
      if (due == null) return;
      final body = await _body(due);
      await due.save(prefs);
      if (!await send(body)) debugPrint('Usage count not taken');
    } catch (e) {
      debugPrint('Usage count failed: $e');
    } finally {
      _sending = false;
    }
  }

  /// What today's count says, or null when it went out already.
  static DueCount? pending(UsageCountState state, DateTime now) {
    final utc = now.toUtc();
    final day = _date(utc);
    if (state.day == day) return null;
    final week = isoWeek(utc);
    final month = day.substring(0, 7);
    return DueCount(
      day: day,
      week: week,
      month: month,
      firstWeek: state.week != week,
      firstMonth: state.month != month,
      newInstall: state.install == 'new',
    );
  }

  /// ISO 8601 week of a UTC date, as YYYY-Www (as the server counts weeks).
  static String isoWeek(DateTime utc) {
    final date = DateTime.utc(utc.year, utc.month, utc.day);
    final thursday = date.add(Duration(days: 4 - date.weekday));
    final firstThursday = DateTime.utc(thursday.year, 1, 4);
    final firstWeekThursday = firstThursday.add(
      Duration(days: 4 - firstThursday.weekday),
    );
    final week = 1 + thursday.difference(firstWeekThursday).inDays ~/ 7;
    return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
  }

  /// The channel to report: the build type when it can be right for the
  /// platform, otherwise `other`.
  static String channelFor(String buildType, String platform) =>
      (_channelPlatforms[buildType] ?? const {}).contains(platform)
      ? buildType
      : 'other';

  static String _date(DateTime utc) =>
      '${utc.year.toString().padLeft(4, '0')}-'
      '${utc.month.toString().padLeft(2, '0')}-'
      '${utc.day.toString().padLeft(2, '0')}';

  static Future<Map<String, Object>> _body(DueCount due) async {
    final info = await PackageInfo.fromPlatform();
    final platform = Platform.operatingSystem;
    return {
      'platform': platform,
      'channel': channelFor(GlobalVars.appBuildType, platform),
      'version': info.buildNumber.isEmpty
          ? info.version
          : '${info.version}+${info.buildNumber}',
      'tv': TvSupport.isTv,
      'consent': TelemetryConsent.isGranted ? 'yes' : 'no',
      'first_week': due.firstWeek,
      'first_month': due.firstMonth,
      'new_install': due.newInstall,
    };
  }

  // Plain dart:io: while the VPN is up, AppTraffic sends it through it.
  static Future<bool> _post(Map<String, Object> body) async {
    final base = dotenv.env['API_BASE_URL'] ?? '';
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client
          .postUrl(Uri.parse('$base/analytics/app-usage'))
          .timeout(const Duration(seconds: 10));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
      final response = await request.close().timeout(
        const Duration(seconds: 10),
      );
      await response.drain<void>();
      return response.statusCode >= 200 && response.statusCode < 300;
    } finally {
      client.close(force: true);
    }
  }
}

/// What the last counts were, from SharedPreferences.
@immutable
class UsageCountState {
  const UsageCountState({this.day, this.week, this.month, this.install});

  factory UsageCountState.from(SharedPreferences prefs) => UsageCountState(
    day: prefs.getString(UsageCount.dayKey),
    week: prefs.getString(UsageCount.weekKey),
    month: prefs.getString(UsageCount.monthKey),
    install: prefs.getString(UsageCount.installKey),
  );

  final String? day;
  final String? week;
  final String? month;
  final String? install;
}

/// Today's count, before it goes out.
@immutable
class DueCount {
  const DueCount({
    required this.day,
    required this.week,
    required this.month,
    required this.firstWeek,
    required this.firstMonth,
    required this.newInstall,
  });

  final String day;
  final String week;
  final String month;
  final bool firstWeek;
  final bool firstMonth;
  final bool newInstall;

  /// Before it goes out, so it goes out at most once.
  Future<void> save(SharedPreferences prefs) async {
    await prefs.setString(UsageCount.dayKey, day);
    await prefs.setString(UsageCount.weekKey, week);
    await prefs.setString(UsageCount.monthKey, month);
    if (newInstall) await prefs.setString(UsageCount.installKey, 'counted');
  }
}
