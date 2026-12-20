// The app's toast, shown through toastification as the app does. The list
// toastification puts toasts in scrolls vertically, so it must not take the
// upward swipe away from the toast. toastification is global and keeps its
// overlay, so every swipe is tried in one test, on one tree.
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:toastification/toastification.dart';

void main() {
  testWidgets('a swipe up, left or right dismisses the toast; down does not', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ToastificationWrapper(
        child: ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => const MaterialApp(home: Scaffold()),
        ),
      ),
    );

    Future<bool> stays(Offset swipe) async {
      ToastUtil.showToast('Hello', duration: const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      await tester.drag(find.text('Hello'), swipe);
      await tester.pumpAndSettle();
      return find.text('Hello').evaluate().isNotEmpty;
    }

    expect(await stays(const Offset(0, -80)), isFalse, reason: 'up');
    expect(await stays(const Offset(-200, 0)), isFalse, reason: 'left');
    expect(await stays(const Offset(200, 0)), isFalse, reason: 'right');
    expect(await stays(const Offset(0, 80)), isTrue, reason: 'down');
    // Lets the kept toast close by itself.
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
  });
}
