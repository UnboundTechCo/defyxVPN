import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Premium status, read from the settings: the server lists premium
/// connection methods only for premium accounts. Null while unknown - the
/// connection methods are not loaded yet (just after launch, or on a fresh
/// install before the first flowline).
bool? premiumStatusOf(SettingsState settings) {
  final methods = settings.groups[SettingsGroupId.connectionMethod]?.items;
  if (methods == null || methods.isEmpty) return null;
  return methods.any((item) => item.isPremium);
}

final premiumStatusProvider = Provider<bool?>(
  (ref) => premiumStatusOf(ref.watch(settingsProvider)),
);

/// Whether Premium works without a sign-in, as its methods came from a file the
/// user imported. Those of an account that just signed out don't count, and
/// neither does anything while it isn't known yet who is signed in.
final premiumFromFileProvider = Provider<bool>((ref) {
  if (ref.watch(authProvider).valueOrNull?.isLoggedIn ?? true) return false;
  final methods = ref.watch(
    settingsProvider.select(
      (settings) => settings.groups[SettingsGroupId.connectionMethod]?.items,
    ),
  );
  return methods?.any((item) => item.isPremium && item.isImported) ?? false;
});

/// Whether ads may be requested or shown: only once the user is known not to
/// be premium. Premium users see no ads at all - not AdMob, not in-house, not
/// the ad consent form - not even briefly while the settings load.
final adsAllowedProvider = Provider<bool>(
  (ref) => ref.watch(premiumStatusProvider) == false,
);
