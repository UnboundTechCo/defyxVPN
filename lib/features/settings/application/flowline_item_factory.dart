import 'package:defyx_vpn/features/settings/domain/settings_item.dart';

/// Builds connection-method rows from the flowline's method maps.
abstract final class FlowlineItemFactory {
  /// Creates a toggle item from flowline data
  static SettingsItem item({
    required String label,
    required String description,
    required int sortOrder,
    bool isEnabled = false,
    bool isPremium = false,
    bool isMarket = false,
    String? id,
    String? kind,
    String? planId,
    String? planName,
    String? country,
    bool isSos = false,
    String? seller,
    List<String> features = const [],
    String? expireAt,
    bool isImported = false,
  }) {
    return SettingsItem(
      id: id ?? label + sortOrder.toString(),
      title: label,
      isEnabled: isEnabled,
      isAccessible: true,
      sortOrder: sortOrder,
      description: description,
      itemType: SettingsItemType.toggle,
      isPremium: isPremium,
      isMarket: isMarket,
      kind: kind,
      planId: planId,
      planName: planName,
      country: country,
      isSos: isSos,
      seller: seller,
      features: features,
      expireAt: expireAt,
      isImported: isImported,
    );
  }

  /// Creates a toggle item from one flowline method. [id], [sortOrder] and
  /// [isEnabled] carry the user's saved state; the rest comes from [flow].
  static SettingsItem fromFlow(
    Map<String, dynamic> flow, {
    required int sortOrder,
    String? id,
    bool? isEnabled,
  }) {
    String? text(String key) {
      final value = flow[key];
      if (value is String) return value.isEmpty ? null : value;
      if (value is num) return value.toString();
      return null;
    }

    return item(
      id: id,
      label: text('label') ?? '',
      description: text('description') ?? '',
      sortOrder: sortOrder,
      isEnabled: isEnabled ?? flow['enabled'] == true,
      isPremium: flow['isPremium'] == true,
      isMarket: flow['isMarket'] == true,
      kind: text('kind'),
      planId: text('planId'),
      planName: text('planName'),
      country: text('country'),
      isSos: flow['sos'] == true,
      seller: text('seller'),
      features: [
        if (flow['features'] case final List<dynamic> features)
          for (final feature in features)
            if (feature is String && feature.isNotEmpty) feature,
      ],
      // The backend already sends expire_at.
      expireAt: text('expireAt') ?? text('expire_at'),
      // Set by the app itself (imported_methods.dart).
      isImported: flow['imported'] == true,
    );
  }

  /// Converts flowline data to settings items
  static List<SettingsItem> fromFlowline(List<dynamic> flowline) {
    return flowline.asMap().entries.map((entry) {
      final flow = Map<String, dynamic>.from(entry.value as Map);
      return fromFlow(flow, sortOrder: entry.key);
    }).toList();
  }
}
