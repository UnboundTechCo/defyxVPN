// D-pad (TV remote) navigation tests for the Android TV "Missing DPad
// functionality" fixes.

import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/shared/widgets/dpad_text_field_scope.dart';
import 'package:defyx_vpn/shared/widgets/tv_focusable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/dpad_test_app.dart';

const _app = dpadTestApp;
const _box = dpadTestBox;

void main() {
  tearDown(() {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  testWidgets('DpadTextFieldScope: Up/Down move focus out of a text field', (
    tester,
  ) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    final above = FocusNode();
    final field = FocusNode();
    final below = FocusNode();
    addTearDown(above.dispose);
    addTearDown(field.dispose);
    addTearDown(below.dispose);

    await tester.pumpWidget(
      _app(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TvFocusable(focusNode: above, onTap: () {}, child: _box()),
            DpadTextFieldScope(
              child: SizedBox(width: 200, child: TextField(focusNode: field)),
            ),
            TvFocusable(focusNode: below, onTap: () {}, child: _box()),
          ],
        ),
      ),
    );

    field.requestFocus();
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'example.com');
    await tester.pump();

    // Without the scope the field would keep these keys for the caret.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(below.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(field.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(above.hasPrimaryFocus, isTrue);
  });

  testWidgets('DpadTextFieldScope: a field is not skipped when the control '
      'above does not line up with its editable area', (tester) async {
    TvSupport.debugIsTv = true;
    addTearDown(() => TvSupport.debugIsTv = false);
    final back = FocusNode(debugLabel: 'back');
    final field = FocusNode(debugLabel: 'field');
    final login = FocusNode(debugLabel: 'login');
    for (final node in [back, field, login]) {
      addTearDown(node.dispose);
    }

    // Like the Premium login: a small back button on the left, then a field
    // whose editable area starts after a prefix icon, then a wide button.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TvFocusable(
                  focusNode: back,
                  onTap: () {},
                  child: _box(width: 40, height: 40),
                ),
              ),
              DpadTextFieldScope(
                child: TextField(
                  focusNode: field,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.mail),
                  ),
                ),
              ),
              TvFocusable(focusNode: login, onTap: () {}, child: _box()),
            ],
          ),
        ),
      ),
    );

    back.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.pump();
    expect(field.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(login.hasPrimaryFocus, isTrue);
  });
}
