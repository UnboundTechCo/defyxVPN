// Diagnostics & Experiments has the switch for the configuration feedback
// question: on by default, and a tap turns the question off.
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:defyx_vpn/shared/widgets/labeled_switch.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/diagnostics_dialog_rig.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the feedback switch is on, and turns off, $locale', (
      tester,
    ) async {
      final container = await pumpDiagnosticsDialog(tester, locale);
      final row = diagnosticsSwitch(
        lookupAppLocalizations(locale).settingsConfigFeedback,
      );
      expect(row, findsOneWidget);
      expect(tester.widget<LabeledSwitch>(row).value, isTrue);

      await tester.tap(
        find.descendant(of: row, matching: find.byType(DefyxSwitch)),
      );
      await tester.pumpAndSettle();
      expect(container.read(configFeedbackSettingProvider), isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
