import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens an in-house ad's [clickUrl] outside the app, after logging the
/// click with where the ad was shown ([shownAt]).
Future<void> openAdClickUrl(
  String clickUrl, {
  required String shownAt,
  required FirebaseAnalyticsService analytics,
}) async {
  if (clickUrl.isEmpty) {
    debugPrint('No click URL provided for internal ad');
    return;
  }

  try {
    final uri = Uri.parse(clickUrl);
    debugPrint('Opening internal ad URL: $clickUrl');

    await analytics.logEvent(
      name: 'ads_internal_ad_clicked',
      parameters: {'click_url': clickUrl, 'shown_at': shownAt},
    );

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      debugPrint('Internal ad URL opened successfully');
    } else {
      debugPrint('Cannot launch URL: $clickUrl');
    }
  } catch (e) {
    debugPrint('Error opening internal ad URL: $e');
  }
}
