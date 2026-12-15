import 'package:defyx_vpn/features/ads/domain/ad_personalization_state.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves the ad personalization state in SharedPreferences.
class AdPersonalizationStore {
  const AdPersonalizationStore();

  static const String attStatusKey = 'ad_personalization_state_att_status';
  static const String canPersonalizeKey =
      'ad_personalization_state_can_personalize';
  static const String vpnProfileSetupKey =
      'ad_personalization_state_vpn_profile_setup';

  /// The saved tracking status index and VPN setup flag, null when unset.
  Future<({int? attStatus, bool? vpnProfileSetup})> read() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      attStatus: prefs.getInt(attStatusKey),
      vpnProfileSetup: prefs.getBool(vpnProfileSetupKey),
    );
  }

  /// Saves [state]; a failure is logged, never thrown.
  Future<void> save(AdPersonalizationState state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(attStatusKey, state.attStatus.index);
      await prefs.setBool(canPersonalizeKey, state.canUsePersonalizedAds);
      await prefs.setBool(vpnProfileSetupKey, state.vpnProfileSetup);
      debugPrint(
        'Persisted ATT state: ${state.attStatus.name}, vpnProfileSetup=${state.vpnProfileSetup}',
      );
    } catch (e) {
      debugPrint('Failed to persist ATT state: $e');
    }
  }
}
