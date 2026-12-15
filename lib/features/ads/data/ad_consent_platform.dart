import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// The platform calls the consent flow makes: the iOS tracking prompt and
/// UMP's answer. Replaceable in tests.
class AdConsentPlatform {
  const AdConsentPlatform();

  bool get isIOS => Platform.isIOS;

  Future<TrackingStatus> trackingStatus() =>
      AppTrackingTransparency.trackingAuthorizationStatus;

  Future<TrackingStatus> requestTracking() =>
      AppTrackingTransparency.requestTrackingAuthorization();

  /// Whether UMP allows ad requests (consent obtained, or not required).
  Future<bool> canRequestAds() => ConsentInformation.instance.canRequestAds();
}
