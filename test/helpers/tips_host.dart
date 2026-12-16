// Shared by the tips card tests: a phone-sized host for [TipsSlider], the
// real Lato font, and a fixed-step settle.

import 'dart:io';

import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_events.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tips_slider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget tipsHost({
  required bool showTips,
  Future<void> Function(String url)? onOpenLink,
  TipEvents? tipEvents,
}) => ScreenUtilInit(
  designSize: const Size(393, 852),
  builder: (_, _) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Stack(
        children: [
          const SizedBox.expand(),
          if (showTips)
            Positioned(
              left: 24,
              right: 24,
              bottom: 150,
              child: TipsSlider(onOpenLink: onOpenLink, tipEvents: tipEvents),
            ),
        ],
      ),
    ),
  ),
);

/// Loads Lato, so the measured text heights are realistic.
Future<void> loadLato() async {
  final lato = FontLoader('Lato');
  for (final file in [
    'assets/fonts/Lato-Regular.ttf',
    'assets/fonts/Lato-Bold.ttf',
  ]) {
    final bytes = File(file).readAsBytesSync();
    lato.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await lato.load();
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
