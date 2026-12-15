import 'package:google_mobile_ads/google_mobile_ads.dart';

/// The AdMob request: VPN and privacy keywords, the app's own page, and
/// [readinessExtras] from the ad readiness coordinator.
AdRequest adMobRequest(Map<String, String> readinessExtras) => AdRequest(
  keywords: [
    // High-value VPN keywords
    'vpn', 'vpn service', 'secure vpn', 'privacy vpn',
    // Security & privacy (high CPM category)
    'online privacy', 'internet security', 'data protection',
    'cybersecurity', 'encryption', 'anonymous browsing',
    // Mobile-specific
    'mobile security', 'smartphone privacy', 'mobile vpn',
    'ios security', 'android security',
    // User intent keywords
    'protect identity', 'hide ip address', 'secure connection',
    'private internet', 'safe browsing',
  ],
  contentUrl: 'https://defyxvpn.com',
  // Personalization follows the UMP consent (the SDK reads it) and,
  // on iOS, the SDK applies the tracking prompt's answer itself.
  // Forcing non-personalized ads on top of that lowered earnings.
  extras: {
    'app_category': 'utilities',
    'app_subcategory': 'vpn',
    'placement': 'main_screen_disconnected',
    ...readinessExtras,
  },
);
