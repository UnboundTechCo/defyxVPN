// The app's toast rules: one toast at a time, and a toast goes with the page
// it came on (go, push or pop), unless it tells of what leads to the next
// page. toastification keeps one manager, made with the first config it
// sees, so every test here uses the app's.
import 'package:defyx_vpn/app/router/toasts_follow_page.dart';
import 'package:defyx_vpn/shared/widgets/toast_util.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';

Future<GoRouter> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: '/a',
    routes: [
      for (final page in ['a', 'b'])
        GoRoute(
          path: '/$page',
          builder: (_, _) => Scaffold(body: Text('page $page')),
        ),
    ],
  );
  addTearDown(router.dispose);
  addTearDown(ToastsFollowPage.follow(router));
  await tester.pumpWidget(
    ToastificationWrapper(
      config: ToastUtil.config,
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (_, _) => MaterialApp.router(routerConfig: router),
      ),
    ),
  );
  return router;
}

Future<ToastificationItem> _show(
  WidgetTester tester,
  String message, {
  bool keep = false,
}) async {
  final item = ToastUtil.showToast(message, keepOnPageChange: keep);
  await tester.pumpAndSettle();
  return item;
}

// Whether toastification still has [item]: a page pushed over can hide it.
bool _open(ToastificationItem item) =>
    toastification.findToastificationItem(item.id) != null;

// Lets every toast close by itself, so none is left for the next test.
Future<void> _finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 6));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a new toast takes the old one\'s place', (tester) async {
    await _pump(tester);
    await _show(tester, 'first');
    await _show(tester, 'second');
    expect(find.text('first'), findsNothing);
    expect(find.text('second'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('another page takes the toast away', (tester) async {
    final router = await _pump(tester);
    await _show(tester, 'hello');
    router.go('/b');
    await tester.pumpAndSettle();
    expect(find.text('page b'), findsOneWidget);
    expect(find.text('hello'), findsNothing);
    await _finish(tester);
  });

  testWidgets('a page pushed over, and its pop, take it away', (tester) async {
    final router = await _pump(tester);
    final under = await _show(tester, 'under');
    router.push('/b');
    await tester.pumpAndSettle();
    expect(_open(under), isFalse);
    final over = await _show(tester, 'over');
    expect(_open(over), isTrue);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('page a'), findsOneWidget);
    expect(_open(over), isFalse);
    await _finish(tester);
  });

  testWidgets('news of what leads to the next page stays', (tester) async {
    final router = await _pump(tester);
    await _show(tester, 'Account deleted', keep: true);
    router.go('/b');
    await tester.pumpAndSettle();
    expect(find.text('Account deleted'), findsOneWidget);
    await _finish(tester);
    expect(find.text('Account deleted'), findsNothing);
  });
}
