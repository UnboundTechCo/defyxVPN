/// The ad box state shared by the AdMob and in-house strategies, and the
/// countdown constants.
library;

/// Countdown duration in seconds before an in-house ad is hidden.
const int countdownDuration = 25;

/// Seconds each AdMob ad stays up before it rotates or hides: AdMob's
/// minimum refresh interval. Faster rotation lowers what each ad earns.
const int adMobDisplaySeconds = 30;

/// How long before an AdMob ad's time is up the next one is requested, so it
/// is ready for the rotation without loading ads that are never shown.
const int adMobPreloadLeadSeconds = 10;

/// Maximum number of ad rotations per connection cycle (conservative UX)
const int maxAdRotations = 3;

/// Shared ad state model used by both GoogleAdStrategy and InternalAdStrategy.
///
/// **State Flag Ownership:**
///
/// GoogleAdStrategy (AdMob ads, disconnected state):
/// - `nativeAdIsLoaded` - True when AdMob NativeAd is loaded and ready (EXCLUSIVE OWNERSHIP)
/// - Uses shared: `adLoadedAt`, `showCountdown`, `countdown`
/// - Sets via: setNativeAd() method ONLY
///
/// InternalAdStrategy  (Internal ads, connected state):
/// - `customImageUrl` - URL of internal ad image to display (EXCLUSIVE OWNERSHIP)
/// - `customClickUrl` - URL to open when internal ad is clicked
/// - `customImageLoadFailed` - True if image failed to load
/// - Uses shared: `showCountdown`, `countdown`
/// - Sets via: setCustomAdData() method (NOTE: does NOT set nativeAdIsLoaded)
///
/// Shared by both strategies:
/// - `adLoadFailed` - True if any ad load failed
/// - `lastErrorCode`, `lastErrorMessage` - Last error info
/// - `countdown`, `showCountdown` - Countdown timer state
/// - `retryCount` - Number of retry attempts
/// - `adLoadedAt` - Timestamp when ad was loaded
///
/// Deprecated/Unused:
/// - `hasFallenBackToInternal` - No longer needed (dual strategy approach)
///
class AdsState {
  // GoogleAdStrategy state (AdMob)
  final bool nativeAdIsLoaded;

  // Shared error tracking
  final bool adLoadFailed;
  final String? lastErrorCode;
  final String? lastErrorMessage;

  // Shared countdown state
  final int countdown;
  final bool showCountdown;

  // Shared metadata
  final DateTime? adLoadedAt;
  final int retryCount;

  // Ad rotation/carousel state (for GoogleAdStrategy)
  final int rotationCount; // How many ads shown this connection cycle
  final bool nextAdReady; // Whether pre-loaded ad is available
  final DateTime? lastRotationAt; // Timestamp of last rotation

  // InternalAdStrategy state (Internal ads)
  final String? customImageUrl;
  final String? customClickUrl;
  final bool customImageLoadFailed;

  // UX tracking
  final bool hasFallenBackToInternal;

  const AdsState({
    this.nativeAdIsLoaded = false,
    this.adLoadFailed = false,
    this.countdown = countdownDuration,
    this.showCountdown = false,
    this.adLoadedAt,
    this.retryCount = 0,
    this.rotationCount = 0,
    this.nextAdReady = false,
    this.lastRotationAt,
    this.lastErrorCode,
    this.lastErrorMessage,
    this.customImageUrl,
    this.customClickUrl,
    this.customImageLoadFailed = false,
    this.hasFallenBackToInternal = false,
  });

  AdsState copyWith({
    bool? nativeAdIsLoaded,
    bool? adLoadFailed,
    int? countdown,
    bool? showCountdown,
    DateTime? adLoadedAt,
    int? retryCount,
    int? rotationCount,
    bool? nextAdReady,
    DateTime? lastRotationAt,
    String? lastErrorCode,
    String? lastErrorMessage,
    String? customImageUrl,
    String? customClickUrl,
    bool? customImageLoadFailed,
    bool? hasFallenBackToInternal,
  }) {
    return AdsState(
      adLoadFailed: adLoadFailed ?? this.adLoadFailed,
      countdown: countdown ?? this.countdown,
      showCountdown: showCountdown ?? this.showCountdown,
      adLoadedAt: adLoadedAt ?? this.adLoadedAt,
      retryCount: retryCount ?? this.retryCount,
      rotationCount: rotationCount ?? this.rotationCount,
      nextAdReady: nextAdReady ?? this.nextAdReady,
      lastRotationAt: lastRotationAt ?? this.lastRotationAt,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      lastErrorMessage: lastErrorMessage ?? this.lastErrorMessage,
      customImageUrl:
          customImageUrl ??
          this.customImageUrl, // Preserve existing value if not provided
      customClickUrl:
          customClickUrl ??
          this.customClickUrl, // Preserve existing value if not provided
      customImageLoadFailed:
          customImageLoadFailed ?? this.customImageLoadFailed,
      hasFallenBackToInternal:
          hasFallenBackToInternal ?? this.hasFallenBackToInternal,
      nativeAdIsLoaded: nativeAdIsLoaded ?? this.nativeAdIsLoaded,
    );
  }

  /// Check if ad needs refresh (older than 15 minutes)
  bool get needsRefresh {
    if (adLoadedAt == null) return true;
    final age = DateTime.now().difference(adLoadedAt!);
    return age.inMinutes >= 15;
  }

  /// Get user-friendly error solution based on error code
  String get errorSolution {
    if (lastErrorCode == null) return '';
    switch (lastErrorCode) {
      case '0':
        return 'Internal SDK error - will retry automatically';
      case '1':
        return 'Invalid ad request - check Ad Unit ID configuration';
      case '2':
        return 'Network error - check internet connection';
      case '3':
        return 'No ad inventory available - normal occurrence';
      default:
        return 'Unknown error - check logs for details';
    }
  }
}
