import 'package:defyx_vpn/core/utils/update_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('minimumForcedVersion', () {
    test('nothing forced gives no minimum', () {
      final forceUpdate = {
        '5.12.5': false,
        '5.13.2': false,
        '5.13.3': false,
        '5.13.3+316': false,
      };
      expect(minimumForcedVersion(forceUpdate, '5.13.2'), isNull);
    });

    test('an earlier forced version stays the minimum after unforced ones', () {
      final forceUpdate = {'5.12.5': true, '5.13.2': false};
      expect(minimumForcedVersion(forceUpdate, '5.13.2'), '5.12.5');
    });

    test('picks the highest forced version the store offers', () {
      final forceUpdate = {'5.10.0': true, '5.12.5': true, '5.13.2': false};
      expect(minimumForcedVersion(forceUpdate, '5.13.2'), '5.12.5');
    });

    test('the latest version itself counts when forced', () {
      final forceUpdate = {'5.12.5': true, '5.13.2': true};
      expect(minimumForcedVersion(forceUpdate, '5.13.2'), '5.13.2');
    });

    test('skips forced versions this store does not offer yet', () {
      // googlePlay is on 5.13.2 while appleStore already has a forced 5.13.3.
      final forceUpdate = {'5.12.5': true, '5.13.3': true};
      expect(minimumForcedVersion(forceUpdate, '5.13.2'), '5.12.5');
    });

    test('build numbers are ignored when comparing', () {
      final forceUpdate = {'5.13.3+316': true};
      expect(minimumForcedVersion(forceUpdate, '5.13.3+320'), '5.13.3+316');
      expect(minimumForcedVersion(forceUpdate, '5.13.2'), isNull);
    });

    test('missing or malformed data gives no minimum', () {
      expect(minimumForcedVersion(null, '5.13.2'), isNull);
      expect(minimumForcedVersion({'5.12.5': true}, null), isNull);
      expect(minimumForcedVersion({'not-a-version': true}, '5.13.2'), isNull);
    });
  });

  group('parseAppVersion', () {
    test('drops the build number', () {
      expect(parseAppVersion('5.13.3+316').toString(), '5.13.3');
    });

    test('returns null for bad input', () {
      expect(parseAppVersion(null), isNull);
      expect(parseAppVersion(''), isNull);
      expect(parseAppVersion('abc'), isNull);
      expect(parseAppVersion(5), isNull);
    });
  });

  group('forStore', () {
    final recommended = {
      'appleStore': '5.16.12',
      'github': '5.17.4',
      'googlePlay': '5.16.12',
      'microsoftStore': '5.16.12',
      'testFlight': '5.16.12+342',
    };

    test('picks the entry of this build type', () {
      expect(forStore(recommended, 'github'), '5.17.4');
      expect(forStore(recommended, 'testFlight'), '5.16.12+342');
    });

    test('reads the appleStore entry for appStore builds', () {
      expect(forStore(recommended, 'appStore'), '5.16.12');
    });

    test('gives nothing when the field is not a map', () {
      expect(forStore(null, 'github'), isNull);
      expect(forStore('5.16.12', 'github'), isNull);
    });
  });

  group('recommendedVersionFor', () {
    test('uses the flowline recommendation when the store offers it', () {
      expect(recommendedVersionFor('5.13.0', '5.13.2+320'), '5.13.0');
    });

    test('caps the recommendation at the latest version of this store', () {
      expect(recommendedVersionFor('5.13.3', '5.13.2+320'), '5.13.2');
    });

    test('gives no recommendation when the flowline does not set one', () {
      expect(recommendedVersionFor(null, '5.13.2'), isNull);
      expect(recommendedVersionFor('not-a-version', '5.13.2'), isNull);
      expect(recommendedVersionFor('5.13.0', null), isNull);
    });
  });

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
