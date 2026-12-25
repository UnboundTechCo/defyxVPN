import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';

/// Where a connection method comes from. Sections show in this order, and
/// DXcore tries them in the same order. The built-in methods it tries as they
/// are listed once the user sorted them (`SettingsGroup.builtInSorted`).
enum MethodSection { premium, market, builtIn, rewards }

/// The flowline's `kind` values that aren't rewards. Any other kind (invite,
/// trial, queue, gift, and ones added later) is a reward.
abstract class MethodKind {
  static const premium = 'premium';
  static const market = 'market';
  static const builtIn = 'builtin';
}

extension MethodSectionOf on SettingsItem {
  MethodSection get section => switch (kind) {
    MethodKind.premium => MethodSection.premium,
    MethodKind.market => MethodSection.market,
    MethodKind.builtIn => MethodSection.builtIn,
    // Flowlines from before `kind` only mark premium and market methods.
    null || '' =>
      isPremium
          ? MethodSection.premium
          : isMarket
          ? MethodSection.market
          : MethodSection.builtIn,
    _ => MethodSection.rewards,
  };
}

/// What can be dragged inside a section: one method, or a plan with its
/// locations.
class MethodBlock {
  const MethodBlock({required this.key, required this.items, this.planId});

  /// The item's id, or [MethodLayout.planKey] for a plan.
  final String key;
  final List<SettingsItem> items;

  /// Set for a plan with more than one location.
  final String? planId;

  bool get isPlan => planId != null;

  List<String> get itemIds => [for (final item in items) item.id];

  /// For a plan: its own config, the method named just like the plan. It's
  /// listed under the plan like the others, by what it is (its subscription
  /// link) rather than the plan's name again.
  SettingsItem? get main => isPlan ? MethodLayout.planMain(items) : null;
}

class MethodSectionGroup {
  const MethodSectionGroup(this.section, this.blocks);

  final MethodSection section;
  final List<MethodBlock> blocks;

  Iterable<SettingsItem> get items => blocks.expand((block) => block.items);
}
