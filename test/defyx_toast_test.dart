import 'package:defyx_vpn/shared/widgets/defyx_toast.dart';
import 'package:defyx_vpn/shared/widgets/swipe_to_dismiss.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (_, _) => MaterialApp(
        home: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Center(child: SizedBox(width: 345, child: child)),
          ),
        ),
      ),
    );

const _toast = DefyxToast(message: 'Hello');

Finder get _icon => find.byWidgetPredicate(
  (w) => w is SvgPicture && w.width != null && w.width! < 30,
);

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(393, 852);
    view.devicePixelRatio = 1;
  });
  tearDown(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.resetPhysicalSize();
    view.resetDevicePixelRatio();
  });

  group('DefyxToast', () {
    testWidgets('left to right: the info icon comes before the message', (
      tester,
    ) async {
      await tester.pumpWidget(_app(_toast));
      final icon = tester.getCenter(_icon).dx;
      final text = tester.getCenter(find.text('Hello')).dx;
      expect(icon, lessThan(text));
    });

    testWidgets('right to left: the info icon is on the right', (tester) async {
      await tester.pumpWidget(_app(_toast, direction: TextDirection.rtl));
      final icon = tester.getCenter(_icon).dx;
      final text = tester.getCenter(find.text('Hello')).dx;
      expect(icon, greaterThan(text));
    });

    testWidgets('right to left: the actions are on the left', (tester) async {
      await tester.pumpWidget(
        _app(
          DefyxToast(
            message: 'Hello',
            actions: [DefyxToastAction(label: 'Yes', onTap: () {})],
          ),
          direction: TextDirection.rtl,
        ),
      );
      final action = tester.getCenter(find.text('YES')).dx;
      final text = tester.getCenter(find.text('Hello')).dx;
      expect(action, lessThan(text));
    });
  });

  group('SwipeToDismiss', () {
    Future<int Function()> pumpSwipeable(WidgetTester tester) async {
      var dismissed = 0;
      await tester.pumpWidget(
        _app(SwipeToDismiss(onDismissed: () => dismissed++, child: _toast)),
      );
      return () => dismissed;
    }

    for (final (name, offset) in [
      ('left', const Offset(-200, 0)),
      ('right', const Offset(200, 0)),
      ('up', const Offset(0, -80)),
    ]) {
      testWidgets('a swipe to the $name dismisses', (tester) async {
        final dismissed = await pumpSwipeable(tester);
        await tester.drag(find.text('Hello'), offset);
        await tester.pumpAndSettle();
        expect(dismissed(), 1);
      });
    }

    testWidgets('a downward swipe does not dismiss', (tester) async {
      final dismissed = await pumpSwipeable(tester);
      await tester.drag(find.text('Hello'), const Offset(0, 200));
      await tester.pumpAndSettle();
      expect(dismissed(), 0);
    });

    testWidgets('a short, slow drag springs back', (tester) async {
      final dismissed = await pumpSwipeable(tester);
      final start = tester.getCenter(find.text('Hello'));
      final gesture = await tester.startGesture(start);
      for (var i = 0; i < 4; i++) {
        await gesture.moveBy(const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 200));
      }
      await gesture.up();
      await tester.pumpAndSettle();
      expect(dismissed(), 0);
      expect(tester.getCenter(find.text('Hello')), start);
    });

    testWidgets('a tap on an action still works', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          SwipeToDismiss(
            onDismissed: () {},
            child: DefyxToast(
              message: 'Hello',
              actions: [DefyxToastAction(label: 'Yes', onTap: () => taps++)],
            ),
          ),
        ),
      );
      await tester.tap(find.text('YES'));
      expect(taps, 1);
    });
  });
}
