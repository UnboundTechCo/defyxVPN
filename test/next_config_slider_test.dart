import 'dart:async';

import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/next_config/next_config_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(
  Future<bool> Function() onNext, {
  Locale locale = const Locale('en'),
}) => ScreenUtilInit(
  designSize: const Size(393, 852),
  builder: (_, _) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(child: NextConfigSlider(onNext: onNext)),
    ),
  ),
);

Finder get _thumb => find.byIcon(Icons.chevron_right_rounded).last;

double _travel(WidgetTester tester) =>
    tester.getSize(find.byType(NextConfigSlider)).width - 58 - 8;

Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('shows the label with the action word', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_host(() async => true));

    expect(find.text('NEXT CONFIG', findRichText: true), findsOneWidget);
  });

  testWidgets('a short drag springs back without switching', (tester) async {
    _phone(tester);
    var calls = 0;
    await tester.pumpWidget(_host(() async => ++calls > 0));

    final start = tester.getCenter(_thumb);
    await tester.drag(_thumb, Offset(_travel(tester) * 0.3, 0));
    await tester.pumpAndSettle();

    expect(calls, 0);
    expect(tester.getCenter(_thumb).dx, closeTo(start.dx, 1));
  });

  testWidgets('sliding to the end switches once and holds while switching', (
    tester,
  ) async {
    _phone(tester);
    var calls = 0;
    await tester.pumpWidget(_host(() async => ++calls > 0));

    await tester.drag(_thumb, Offset(_travel(tester), 0));
    await _frames(tester);

    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.tap(find.byType(NextConfigSlider));
    await _frames(tester);
    expect(calls, 1);
  });

  testWidgets('a tap switches, and a refusal returns the thumb', (
    tester,
  ) async {
    _phone(tester);
    final answer = Completer<bool>();
    var calls = 0;
    await tester.pumpWidget(
      _host(() {
        calls++;
        return answer.future;
      }),
    );
    final start = tester.getCenter(_thumb);

    await tester.tap(find.byType(NextConfigSlider));
    await _frames(tester);
    expect(calls, 1);

    answer.complete(false);
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(tester.getCenter(_thumb).dx, closeTo(start.dx, 1));

    await tester.tap(find.byType(NextConfigSlider));
    await _frames(tester);
    expect(calls, 2);
  });

  testWidgets('in Farsi the thumb slides toward the left', (tester) async {
    _phone(tester);
    var calls = 0;
    await tester.pumpWidget(
      _host(() async => ++calls > 0, locale: const Locale('fa')),
    );

    expect(find.text('کانفیگ بعدی', findRichText: true), findsOneWidget);
    final slider = tester.getRect(find.byType(NextConfigSlider));
    expect(tester.getCenter(_thumb).dx, greaterThan(slider.center.dx));

    await tester.drag(_thumb, Offset(_travel(tester), 0));
    await tester.pumpAndSettle();
    expect(calls, 0);

    await tester.drag(_thumb, Offset(-_travel(tester), 0));
    await _frames(tester);
    expect(calls, 1);
  });

  testWidgets('a remote or keyboard switches with OK', (tester) async {
    _phone(tester);
    var calls = 0;
    await tester.pumpWidget(_host(() async => ++calls > 0));

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await _frames(tester);

    expect(calls, 1);
  });
}
