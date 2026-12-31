// The switch rows of Diagnostics & Experiments are spaced alike, the
// Assistant's too.
import 'package:defyx_vpn/core/config/app_features.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_assistant_rows.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/diagnostics/diagnostics_rows.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/diagnostics_dialog_rig.dart';

void main() {
  setUp(AppFeatures.debugEnableAll);
  tearDown(AppFeatures.debugReset);

  for (final language in ['en', 'fa']) {
    testWidgets('the Assistant rows are as far apart as the rest, $language', (
      tester,
    ) async {
      await pumpDiagnosticsDialog(tester, Locale(language));

      final gaps = tester
          .widgetList(find.byType(DiagnosticsRowGap))
          .map((gap) => tester.getSize(find.byWidget(gap)).height)
          .toSet();
      expect(gaps, hasLength(1));

      final rows = find.descendant(
        of: find.byType(DiagnosticsAssistantRows),
        matching: find.byType(DiagnosticsSwitchRow),
      );
      expect(rows, findsNWidgets(2));
      expect(
        tester.getRect(rows.last).top - tester.getRect(rows.first).bottom,
        closeTo(gaps.single, 0.01),
      );
    });
  }
}
