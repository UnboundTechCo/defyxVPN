import 'dart:io';

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

/// Goldens are made on macOS; other hosts rasterize slightly differently, so
/// they are skipped there. They pin the UI while widgets are split up.
final Object goldenSkip = Platform.isMacOS
    ? false
    : 'goldens are generated on macOS';

/// The screens the goldens are taken on, with the design size the app
/// picks for them (see App._getDesignSize).
enum GoldenDevice {
  phone(Size(393, 852), Size(393, 852), isTv: false),
  tv(Size(1280, 720), Size(1440, 900), isTv: true);

  const GoldenDevice(this.size, this.designSize, {required this.isTv});

  final Size size;
  final Size designSize;
  final bool isTv;
}

/// Event channels the widgets listen to at start-up, answered with nothing.
const _silentEventChannels = [
  'com.defyx.vpn_events',
  'dev.fluttercommunity.plus/charging',
];

/// Pumps [child] the way the app hosts it, on [device] (or a [size] screen
/// scaled as [device]) with the system's [insets] (status bar, home bar),
/// lets assets (SVG, Lottie) load in real time, and leaves the clock at
/// [settle] so repeating animations are caught at the same frame every
/// time.
Future<void> pumpGolden(
  WidgetTester tester,
  Widget child, {
  required GoldenDevice device,
  List<Override> overrides = const [],
  Duration settle = const Duration(milliseconds: 500),
  Color background = const Color(0xFF0B1C1B),
  Locale? locale,
  Size? size,
  EdgeInsets insets = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = size ?? device.size;
  tester.view.devicePixelRatio = 1;
  final padding = FakeViewPadding(
    left: insets.left,
    top: insets.top,
    right: insets.right,
    bottom: insets.bottom,
  );
  tester.view.padding = padding;
  tester.view.viewPadding = padding;
  addTearDown(tester.view.reset);
  TvSupport.debugIsTv = device.isTv;
  addTearDown(() => TvSupport.debugIsTv = false);
  final messenger = tester.binding.defaultBinaryMessenger;
  for (final channel in _silentEventChannels) {
    messenger.setMockStreamHandler(
      EventChannel(channel),
      MockStreamHandler.inline(onListen: (_, _) {}),
    );
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: ScreenUtilInit(
        designSize: device.designSize,
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(backgroundColor: background, body: child),
        ),
      ),
    ),
  );
  await loadAssets(tester);
  await tester.pump(settle);
}

/// Gives asynchronously loaded pictures real time to decode, then redraws.
Future<void> loadAssets(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

/// Where a golden for [name] on [device] is stored.
String goldenFile(String name, GoldenDevice device) =>
    'goldens/${name}_${device.name}.png';
