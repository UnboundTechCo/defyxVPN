import 'package:defyx_vpn/features/notifications/domain/app_notification.dart';
import 'package:defyx_vpn/features/notifications/presentation/notification_dialog.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

AppNotification notification({String? url}) => AppNotification(
  id: '1',
  title: 'New servers',
  body: 'We added faster servers.',
  url: url,
  sentAt: DateTime.utc(2026, 12, 18),
  expiresAt: DateTime.utc(2026, 12, 20),
);

void main() {
  late AppLocalizations l10n;

  Future<void> open(WidgetTester tester, AppNotification n) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (context, child) => MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return Scaffold(
                body: TextButton(
                  onPressed: () => NotificationDialog.show(context, n),
                  child: const Text('open'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the text and closes with "Got it"', (tester) async {
    await open(tester, notification());
    expect(find.text('New servers'), findsOneWidget);
    expect(find.text('We added faster servers.'), findsOneWidget);
    expect(find.text(l10n.notificationOpenLink), findsNothing);

    await tester.tap(find.text(l10n.gotIt));
    await tester.pumpAndSettle();
    expect(find.text('New servers'), findsNothing);
  });

  testWidgets('offers a link only when the app may open it', (tester) async {
    await open(tester, notification(url: 'https://t.me/defyxvpn_bot'));
    expect(find.text(l10n.notificationOpenLink), findsOneWidget);
  });

  testWidgets('hides a link the app must not open', (tester) async {
    await open(tester, notification(url: 'tg://resolve?domain=x'));
    expect(find.text(l10n.notificationOpenLink), findsNothing);
  });
}
