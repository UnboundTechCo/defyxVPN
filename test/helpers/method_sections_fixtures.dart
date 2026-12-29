import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/settings/domain/settings_constants.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_secure_storage.dart';

// Shared by the method-section tests.

SettingsItem methodItem(
  String id, {
  int order = 0,
  bool on = true,
  String? kind,
  bool isPremium = false,
  bool isMarket = false,
  String? planId,
  String? expireAt,
}) => SettingsItem(
  id: id,
  title: id,
  isEnabled: on,
  isAccessible: true,
  sortOrder: order,
  kind: kind,
  isPremium: isPremium,
  isMarket: isMarket,
  planId: planId,
  expireAt: expireAt,
);

String inDaysFromNow(int days) =>
    DateTime.now().toUtc().add(Duration(days: days)).toIso8601String();

/// Gold in two countries with its SOS, a market method, and two built-in
/// methods, one of them off.
List<SettingsItem> methodSectionDemoItems() {
  return MethodLayout.normalize([
    for (final (label, country) in [('Gold DE', 'DE'), ('Gold NL', 'NL')])
      SettingsItem(
        id: label,
        title: label,
        isEnabled: true,
        isAccessible: true,
        kind: 'premium',
        planId: 'g',
        planName: 'Gold',
        country: country,
      ),
    const SettingsItem(
      id: 'Gold SOS',
      title: 'Gold SOS',
      isEnabled: true,
      isAccessible: true,
      kind: 'premium',
      planId: 'g',
      planName: 'Gold',
      isSos: true,
    ),
    SettingsItem(
      id: 'Fast',
      title: 'Fast',
      isEnabled: true,
      isAccessible: true,
      kind: 'market',
      seller: 'NovaNet',
      expireAt: inDaysFromNow(9),
    ),
    methodItem('Alpha'),
    methodItem('Bravo', on: false),
  ]);
}

/// Starts a [SettingsNotifier] over [storage] seeded with [flowline] and,
/// when given, a list [saved] by the app before sections existed.
Future<(ProviderContainer, SettingsNotifier)> startSettingsNotifier(
  FakeSecureStorage storage, {
  required List<Map<String, dynamic>> flowline,
  List<SettingsItem>? saved,
  List<Override> overrides = const [],
}) async {
  storage.values[flowLineKey] = jsonEncode(flowline);
  if (saved != null) {
    storage.values[SettingsStorageKey.appSettings] = jsonEncode({
      SettingsGroupId.connectionMethod: {
        'id': SettingsGroupId.connectionMethod,
        'title': 'CONNECTION METHOD',
        'isDraggable': true,
        // Saved by the app before sections: no kind, plan or dates.
        'items': [
          for (final item in saved)
            {
              'id': item.id,
              'title': item.title,
              'isEnabled': item.isEnabled,
              'isAccessible': true,
              'sortOrder': item.sortOrder,
              'itemType': 'toggle',
              'isPremium': item.isPremium,
              'isMarket': item.isMarket,
            },
        ],
      },
    });
  }
  final container = ProviderContainer(
    overrides: [secureStorageProvider.overrideWithValue(storage), ...overrides],
  );
  addTearDown(container.dispose);
  final notifier = container.read(settingsProvider.notifier);
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
  return (container, notifier);
}

/// The method titles in section order.
List<String> methodSectionOrder(ProviderContainer container) {
  final group = container
      .read(settingsProvider)
      .groups[SettingsGroupId.connectionMethod]!;
  return [
    for (final section in MethodLayout.sections(group.items))
      for (final item in section.items) item.title,
  ];
}
