// The configuration feedback host on a phone, connected, for its tests.
import 'dart:convert';

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/connection_methods/application/group_provider.dart';
import 'package:defyx_vpn/features/settings/application/settings_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_rating_provider.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:defyx_vpn/features/vpn/presentation/config_feedback_host.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'fake_secure_storage.dart';
import 'recorded_analytics.dart';

/// Notes what the core would be told.
class RecordedRating implements ConnectionRatingPort {
  final ratings = <bool>[];

  @override
  Future<bool> rateConnection({required bool good}) async {
    ratings.add(good);
    return true;
  }
}

class FakeConnection extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.connected);

  void set(ConnectionStatus status) => state = ConnectionState(status: status);
}

Finder get feedbackLike => _icon('assets/icons/thumb_up.svg');
Finder get feedbackDislike => _icon('assets/icons/thumb_down.svg');

Finder _icon(String asset) => find.byWidgetPredicate(
  (widget) =>
      widget is SvgPicture &&
      widget.bytesLoader is SvgAssetLoader &&
      (widget.bytesLoader as SvgAssetLoader).assetName == asset,
);

/// The feedback host on a phone, connected over [method].
Future<ProviderContainer> pumpConfigFeedback(
  WidgetTester tester, {
  Map<String, Object> method = const {'label': 'Warp', 'enabled': true},
  RecordedAnalytics? analytics,
  RecordedRating? rating,
  ValueNotifier<bool>? hostShown,
  ValueNotifier<bool>? adShowing,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final shown = hostShown ?? ValueNotifier(true);
  addTearDown(shown.dispose);
  final ad = adShowing ?? ValueNotifier(false);
  addTearDown(ad.dispose);
  SharedPreferences.setMockInitialValues({});
  final storage = FakeSecureStorage();
  storage.values[flowLineKey] = jsonEncode([method]);
  final container = ProviderContainer(
    overrides: [
      connectionStateProvider.overrideWith(FakeConnection.new),
      secureStorageProvider.overrideWithValue(storage),
      connectionRatingPortProvider.overrideWithValue(
        rating ?? RecordedRating(),
      ),
    ],
  );
  addTearDown(container.dispose);
  // The app has read its settings long before it asks.
  container.read(settingsProvider);
  container
      .read(groupStateProvider.notifier)
      .setGroupName('${method['label']}');
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ToastificationWrapper(
        config: ToastUtil.config,
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ValueListenableBuilder(
                valueListenable: shown,
                builder: (_, shown, _) => shown
                    ? ValueListenableBuilder(
                        valueListenable: ad,
                        builder: (_, adShowing, _) => ConfigFeedbackHost(
                          adShowing: adShowing,
                          analytics: analytics,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return container;
}

/// Lets the toast on screen time out: the toasts outlive a test.
Future<void> feedbackTimesOut(WidgetTester tester) async {
  await tester.pump(ConfigFeedbackHost.showFor);
  await tester.pumpAndSettle();
}
