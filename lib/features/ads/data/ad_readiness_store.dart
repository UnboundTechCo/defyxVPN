import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/domain/ad_consent_rules.dart';
import 'package:defyx_vpn/features/ads/domain/ad_readiness_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves the ad readiness state in SharedPreferences, and reads (then
/// clears) the keys older versions used.
class AdReadinessStore {
  const AdReadinessStore();

  static const String storageKey = 'ad_readiness_state_v1';
  static const String legacyPrivacyShownKey = 'privacy_notice_shown';
  static const String legacyVpnSetupKey =
      'ad_personalization_state_vpn_profile_setup';
  static const String legacyAttStatusKey =
      'ad_personalization_state_att_status';
  static const String legacyCanPersonalizeKey =
      'ad_personalization_state_can_personalize';

  /// The saved state, or null when none is saved. Throws when it doesn't
  /// parse.
  Future<AdReadinessState?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stateJson = prefs.getString(storageKey);
    return stateJson == null
        ? null
        : AdReadinessState.fromJsonString(stateJson);
  }

  /// What the old keys hold, or null when they hold nothing.
  Future<LegacyAdReadiness?> readLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    final legacy = LegacyAdReadiness(
      privacyShown: prefs.getBool(legacyPrivacyShownKey) ?? false,
      vpnSetup: prefs.getBool(legacyVpnSetupKey) ?? false,
      attStatus: prefs.getInt(legacyAttStatusKey),
    );
    return legacy.hasAny ? legacy : null;
  }

  Future<void> removeLegacy() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(legacyPrivacyShownKey);
    await prefs.remove(legacyVpnSetupKey);
    await prefs.remove(legacyAttStatusKey);
    await prefs.remove(legacyCanPersonalizeKey);
  }

  /// Saves [state]; a failure is logged, never thrown.
  Future<void> save(AdReadinessState state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, state.toJsonString());
    } catch (e) {
      AppLog.error('Failed to persist ad readiness state: $e');
    }
  }
}
