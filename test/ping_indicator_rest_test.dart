import 'package:defyx_vpn/features/home/application/main_screen_provider.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/connection/ping_indicator.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Shows a ping that failed (0) for [seconds]; whether it still shimmers.
Future<bool> _shimmersAfter(WidgetTester tester, int seconds) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [pingProvider.overrideWith((ref) => '0')],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: PingIndicator()),
        ),
      ),
    ),
  );
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  return tester.binding.hasScheduledFrame;
}

void main() {
  testWidgets('a failed ping stops shimmering on Windows', (tester) async {
    expect(await _shimmersAfter(tester, 3), isTrue);
    expect(await _shimmersAfter(tester, 7), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('a failed ping shimmers on elsewhere', (tester) async {
    expect(await _shimmersAfter(tester, 10), isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
