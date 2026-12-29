import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/settings/domain/settings_group.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group_widget.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'method_sections_fixtures.dart';

/// Pumps the connection-method group under a focusable box [above];
/// returns what it reports.
Future<
  ({
    List<String> plans,
    List<(String, bool)> expansions,
    List<String> toggled,
    List<(int from, int to)> moves,
  })
>
pumpMethodSections(
  WidgetTester tester, {
  required FocusNode above,
  List<SettingsItem>? methods,
  List<String> disabledPlans = const [],
  Map<String, bool> expanded = const {},
  List<String> bestMethods = const [],
  List<String> fastest = const [],
  List<String> sortedPlans = const [],
  bool builtInSorted = false,
  Locale? locale,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final plans = <String>[];
  final toggled = <String>[];
  final moves = <(int, int)>[];
  final expansions = <(String, bool)>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [hapticsProvider.overrideWith(() => HapticsNotifier(prefs))],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (context, child) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  TvFocusable(
                    focusNode: above,
                    onTap: () {},
                    child: const SizedBox(width: 200, height: 40),
                  ),
                  SettingsGroupWidget(
                    group: SettingsGroup(
                      id: 'connection_method',
                      title: 'CONNECTION METHOD',
                      items: methods ?? methodSectionDemoItems(),
                      isDraggable: true,
                      disabledPlans: disabledPlans,
                      expanded: expanded,
                      bestMethods: bestMethods,
                      fastest: fastest,
                      sortedPlans: sortedPlans,
                      builtInSorted: builtInSorted,
                    ),
                    onToggle: (groupId, itemId) => toggled.add(itemId),
                    onReorderBlocks: (_, from, to) => moves.add((from, to)),
                    onTogglePlan: plans.add,
                    onExpandedChange: (key, expanded) =>
                        expansions.add((key, expanded)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (plans: plans, expansions: expansions, toggled: toggled, moves: moves);
}
