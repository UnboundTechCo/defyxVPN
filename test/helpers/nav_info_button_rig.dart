import 'package:defyx_vpn/app/shell/navbar/widgets/nav_info_button.dart';
import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_secure_storage.dart';
import 'story_fixtures.dart';

const infoButtonTip = Hint(
  message: 'Use split tunnel for one app.',
  campaign: 'c1',
);

/// Shows the nav bar's info button alone, with a story from each of [hints].
Future<void> pumpInfoButton(
  WidgetTester tester, {
  required FakeSecureStorage storage,
  required FocusNode focus,
  required VoidCallback onOpenMenu,
  List<Hint> hints = const [infoButtonTip],
  bool haptics = true,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        secureStorageProvider.overrideWithValue(storage),
        hapticsProvider.overrideWith(() => FakeHaptics(on: haptics)),
        selectedHintsProvider.overrideWith((ref) async => hints),
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: NavInfoButton(focusNode: focus, onOpenMenu: onOpenMenu),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
