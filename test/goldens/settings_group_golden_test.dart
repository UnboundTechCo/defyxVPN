// Golden: SettingsGroupWidget with every kind of connection method (a premium
// plan with locations, a market method, built-ins, one off), the same sorted
// by the app, and the escape mode switches, on a phone and a TV.
import 'package:defyx_vpn/features/settings/application/settings_factory.dart';
import 'package:defyx_vpn/features/connection_methods/domain/method_layout.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group_widget.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'golden_harness.dart';

SettingsItem _method(String title, {String? kind, bool on = true}) =>
    SettingsItem(
      id: title,
      title: title,
      isEnabled: on,
      isAccessible: true,
      kind: kind,
    );

final _methods = MethodLayout.normalize([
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
  // A fixed date far ahead, so the remaining time never changes the picture.
  const SettingsItem(
    id: 'Fast',
    title: 'Fast',
    isEnabled: true,
    isAccessible: true,
    kind: 'market',
    seller: 'NovaNet',
    expireAt: '2999-01-01T00:00:00Z',
  ),
  _method('Alpha'),
  _method('Bravo', on: false),
]);

final _groups = {
  'methods': SettingsGroup(
    id: 'connection_method',
    title: 'CONNECTION METHOD',
    items: _methods,
    isDraggable: true,
  ),
  'methods_best_first': SettingsGroup(
    id: 'connection_method',
    title: 'CONNECTION METHOD',
    items: _methods,
    isDraggable: true,
    expanded: const {'section:builtIn': true},
    builtInSorted: false,
    sortedPlans: const [],
    bestMethods: const ['Alpha'],
    fastest: const ['Gold DE', 'Gold NL'],
  ),
  'escape_mode': SettingsFactory.createTrafficControlGroup(
    title: 'ESCAPE MODE',
    splitTunnelTitle: 'SPLIT TUNNEL',
    splitTunnelSubtitle: 'INCLUDED',
    deepScanTitle: 'DEEP SCAN',
    killSwitchTitle: 'KILL SWITCH',
    splitTunnelEnabled: true,
    killSwitchEnabled: false,
    deepScanEnabled: true,
  ),
};

void main() {
  for (final device in GoldenDevice.values) {
    for (final MapEntry(key: name, value: group) in _groups.entries) {
      testWidgets('$name on ${device.name}', (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        await pumpGolden(
          tester,
          SingleChildScrollView(
            child: SettingsGroupWidget(
              group: group,
              onToggle: (_, _) {},
              onReorderBlocks: (_, _, _) {},
              onTogglePlan: (_) {},
              onExpandedChange: (_, _) {},
            ),
          ),
          device: device,
          overrides: [
            hapticsProvider.overrideWith(() => HapticsNotifier(prefs)),
          ],
        );
        await tester.pumpAndSettle();
        await loadAssets(tester);
        await expectLater(
          find.byType(SettingsGroupWidget),
          matchesGoldenFile(goldenFile('settings_group_$name', device)),
        );
      }, skip: goldenSkip != false);
    }
  }
}
