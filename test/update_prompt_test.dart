// Which update prompt a version gets, and when the reminder is due again.

import 'package:defyx_vpn/features/app_update/domain/update_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('updatePromptFor', () {
    final minimum = parseAppVersion('5.12.5');
    final recommended = parseAppVersion('5.13.0');

    test('below the minimum is required, even if also below recommended', () {
      expect(
        updatePromptFor(
          installed: parseAppVersion('5.12.4+300'),
          minimum: minimum,
          recommended: recommended,
        ),
        UpdatePrompt.required,
      );
    });

    test('at the minimum but below recommended is only a reminder', () {
      expect(
        updatePromptFor(
          installed: parseAppVersion('5.12.5+301'),
          minimum: minimum,
          recommended: recommended,
        ),
        UpdatePrompt.recommended,
      );
    });

    test('at or above the recommended version gives no prompt', () {
      expect(
        updatePromptFor(
          installed: parseAppVersion('5.13.0+310'),
          minimum: minimum,
          recommended: recommended,
        ),
        UpdatePrompt.none,
      );
      expect(
        updatePromptFor(
          installed: parseAppVersion('5.14.0'),
          minimum: minimum,
          recommended: recommended,
        ),
        UpdatePrompt.none,
      );
    });

    test('at or above recommended but below the latest is a newer version', () {
      expect(
        updatePromptFor(
          installed: parseAppVersion('5.13.0+310'),
          minimum: minimum,
          recommended: recommended,
          latest: parseAppVersion('5.13.2+320'),
        ),
        UpdatePrompt.available,
      );
    });

    test('below recommended stays recommended when a newer version exists', () {
      expect(
        updatePromptFor(
          installed: parseAppVersion('5.12.5'),
          minimum: minimum,
          recommended: recommended,
          latest: parseAppVersion('5.13.2'),
        ),
        UpdatePrompt.recommended,
      );
    });

    test('at the latest version there is no prompt', () {
      expect(
        updatePromptFor(
          installed: parseAppVersion('5.13.2+320'),
          minimum: minimum,
          recommended: recommended,
          latest: parseAppVersion('5.13.2'),
        ),
        UpdatePrompt.none,
      );
    });

    test('without a minimum or recommendation there is no prompt', () {
      expect(
        updatePromptFor(installed: parseAppVersion('5.0.0')),
        UpdatePrompt.none,
      );
    });

    test('an unreadable installed version never forces an update', () {
      expect(
        updatePromptFor(
          installed: null,
          minimum: minimum,
          recommended: recommended,
        ),
        UpdatePrompt.none,
      );
    });
  });

  group('isUpdateReminderDue', () {
    final shown = DateTime(2026, 12, 1, 9);

    test('is due when nothing was shown yet', () {
      expect(isUpdateReminderDue(null, shown), isTrue);
    });

    test('is not due again within the interval', () {
      expect(
        isUpdateReminderDue(
          shown,
          shown.add(updateReminderInterval - const Duration(minutes: 1)),
        ),
        isFalse,
      );
    });

    test('is due again once the interval has passed', () {
      expect(
        isUpdateReminderDue(shown, shown.add(updateReminderInterval)),
        isTrue,
      );
    });
  });
}
