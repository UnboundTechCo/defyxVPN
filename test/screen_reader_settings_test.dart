// The connection methods as VoiceOver and TalkBack read them: a row is one
// switch with a name, and its menu moves it, which others do by dragging.
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/method_sections_fixtures.dart';
import 'helpers/method_sections_pump.dart';
import 'helpers/screen_reader.dart';

/// Shows the methods, all lists open, on a screen where they fit.
Future<({List<String> toggled, List<(int, int)> moves})> _pump(
  WidgetTester tester,
) async {
  tester.view
    ..physicalSize = const Size(393, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final above = FocusNode();
  addTearDown(above.dispose);
  final seen = await pumpMethodSections(
    tester,
    above: above,
    methods: [
      ...methodSectionDemoItems(),
      const SettingsItem(
        id: 'Silver FR',
        title: 'Silver FR',
        isEnabled: true,
        isAccessible: true,
        kind: 'premium',
        planId: 's',
        planName: 'Silver',
        country: 'FR',
      ),
    ],
    expanded: {'section:builtIn': true},
  );
  return (toggled: seen.toggled, moves: seen.moves);
}

void main() {
  testWidgets('a method is one switch that says whether it is on', (
    tester,
  ) async {
    final seen = await _pump(tester);

    expect(
      readScreen(tester),
      containsAllInOrder([
        startsWith('ALPHA [button, on, press'),
        startsWith('BRAVO [button, off, press'),
      ]),
    );
    press(tester, 'BRAVO');
    expect(seen.toggled, ['Bravo']);
  });

  testWidgets('a method and a plan move without dragging', (tester) async {
    final seen = await _pump(tester);

    chooseAction(tester, 'ALPHA', 'Move down');
    chooseAction(tester, 'BRAVO', 'Move up');
    chooseAction(tester, 'GOLD', 'Move down');
    expect(seen.moves, [(0, 1), (1, 0), (0, 1)]);
    // Nothing with a menu is without a name, the plan's box included.
    expect(
      readScreen(tester).where((line) => line.contains('Move')),
      everyElement(isNot(startsWith(' '))),
    );
  });
}
