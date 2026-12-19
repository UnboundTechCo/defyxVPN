import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the connection [methods] give support access: a Premium method
/// that doesn't come from a donated (gift) plan, as the server decides
/// (market-backend SupportAccess). Without a `kind` (older flowlines), any
/// Premium method counts.
bool supportPremiumOf(Iterable<SettingsItem> methods) =>
    methods.any((item) => item.isPremium && item.kind != 'gift');

/// Whether this user may open tickets: from the Defyx Assistant chat, or with
/// the website's form. Only users with Premium; everyone else is offered
/// Premium in their place, also while the methods are still unknown.
final assistantTicketsAllowedProvider = Provider<bool>((ref) {
  final groups = ref.watch(settingsProvider).groups;
  return supportPremiumOf(
    groups[SettingsGroupId.connectionMethod]?.items ?? const [],
  );
});
