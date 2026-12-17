import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether this user may open tickets from the Defyx Assistant chat: only
/// users with Premium. Everyone else is offered Premium in their place, also
/// while the premium status is still unknown.
final assistantTicketsAllowedProvider = Provider<bool>(
  (ref) => ref.watch(premiumStatusProvider) == true,
);
