import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/split_tunnel/application/geo_site_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_geo_sites_tab.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/defyx_switch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_geo_site_api.dart';
import 'helpers/fake_secure_storage.dart';

const _iran = GeoSiteList(
  countryCode: 'ir',
  name: 'Iran',
  nativeName: 'ایران',
  addresses: ['bmi.ir', 'shaparak.ir'],
);
const _russia = GeoSiteList(
  countryCode: 'ru',
  name: 'Russia',
  addresses: ['gosuslugi.ru'],
);

const _excludeNote =
    "Your country's sites skip the VPN only in EXCLUDE SELECTED mode. "
    'Picking a country switches to it.';

late FakeGeoSiteApi _api;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  SplitTunnelMode mode = SplitTunnelMode.excludeSelected,
  Locale locale = const Locale('en'),
}) async {
  final container = ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(FakeSecureStorage()),
      geoSiteRepositoryProvider.overrideWithValue(fakeGeoSiteRepository(_api)),
    ],
  );
  addTearDown(container.dispose);
  await container.read(splitTunnelProvider.notifier).setMode(mode);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        builder: (context, child) => MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: CustomScrollView(
              slivers: [SplitTunnelGeoSitesTab(query: '')],
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

List<bool> _switches(WidgetTester tester) => [
  for (final s in tester.widgetList<DefyxSwitch>(find.byType(DefyxSwitch)))
    s.value,
];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _api = FakeGeoSiteApi([_iran, _russia]);
  });

  testWidgets('lists the countries in their own name', (tester) async {
    await _pump(tester);

    expect(find.text('ایران'), findsOneWidget);
    expect(find.text('Iran · 2 sites'), findsOneWidget);
    expect(find.text('Russia'), findsOneWidget);
    expect(find.text('1 site'), findsOneWidget);
    expect(find.text(_excludeNote), findsNothing);
  });

  testWidgets('one country at a time is picked, and again unpicks', (
    tester,
  ) async {
    final container = await _pump(tester);
    String? picked() => container.read(splitTunnelProvider).geoSite;

    await tester.tap(find.text('ایران'));
    await tester.pumpAndSettle();
    expect(picked(), 'ir');
    expect(_switches(tester), [true, false]);

    await tester.tap(find.text('Russia'));
    await tester.pumpAndSettle();
    expect(picked(), 'ru');
    expect(_switches(tester), [false, true]);

    await tester.tap(find.text('Russia'));
    await tester.pumpAndSettle();
    expect(picked(), isNull);
    expect(
      container.read(splitTunnelProvider).mode,
      SplitTunnelMode.excludeSelected,
    );
  });

  for (final mode in [SplitTunnelMode.off, SplitTunnelMode.onlySelected]) {
    testWidgets('in ${mode.name}, picking a country switches to exclude', (
      tester,
    ) async {
      final container = await _pump(tester, mode: mode);
      expect(find.text(_excludeNote), findsOneWidget);

      await tester.tap(find.text('Russia'));
      await tester.pumpAndSettle();

      expect(
        container.read(splitTunnelProvider).mode,
        SplitTunnelMode.excludeSelected,
      );
      expect(find.text(_excludeNote), findsNothing);
    });
  }

  testWidgets('offers a retry when the list does not load', (tester) async {
    _api.fails = true;
    await _pump(tester);
    expect(
      find.text(
        "Couldn't load the countries. Check your internet and try again.",
      ),
      findsOneWidget,
    );

    _api.fails = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('ایران'), findsOneWidget);
  });

  testWidgets('in Persian the row keeps its sides, only the text is RTL', (
    tester,
  ) async {
    await _pump(tester, locale: const Locale('fa'));

    final flag = tester.getCenter(find.text('🇮🇷'));
    final name = tester.getCenter(find.text('ایران'));
    final toggle = tester.getCenter(find.byType(DefyxSwitch).first);
    expect(flag.dx, lessThan(name.dx));
    expect(name.dx, lessThan(toggle.dx));
    expect(find.text('Iran · 2 سایت'), findsOneWidget);
  });
}
