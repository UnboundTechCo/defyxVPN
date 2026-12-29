import 'package:defyx_vpn/app/app_frame.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:defyx_vpn/features/premium/application/auth_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

import 'app_fonts.dart';
import 'fake_flowline_service.dart';
import 'premium_landing_harness.dart';

/// Signed in; counts the sign-outs.
class SignedInAuth extends FakeAuth {
  SignedInAuth() : super(true);

  int logouts = 0;

  @override
  Future<void> logout() async => logouts++;
}

/// Pumps [child], a marketplace page, on a [size] screen (a phone) for a
/// signed-in user, with the app's fonts and toasts.
Future<SignedInAuth> pumpPremiumPage(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  Locale locale = const Locale('en'),
  Size size = const Size(393, 852),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await loadAppFonts();
  useAppFontFor(locale.languageCode);
  final auth = SignedInAuth();
  final container = ProviderContainer(
    overrides: [
      authProvider.overrideWith(() => auth),
      flowlineServiceProvider.overrideWithValue(FakeFlowlineService()),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await container.read(authProvider.future);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: appDesignSize(size),
          builder: (_, _) => MaterialApp(
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return auth;
}
