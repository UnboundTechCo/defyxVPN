// The COUNTRIES tab of the split tunnel page is always shown, but opens only
// in the exclude mode, the one mode a country's sites skip the tunnel in.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/split_tunnel/application/geo_site_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/split_tunnel_screen.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_addresses_tab.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_geo_sites_tab.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_tab_bar.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fake_geo_site_api.dart';
import 'helpers/fake_secure_storage.dart';

class _Disconnected extends ConnectionStateNotifier {
  @override
  ConnectionState build() =>
      const ConnectionState(status: ConnectionStatus.disconnected);
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  SplitTunnelMode mode, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final api = FakeGeoSiteApi([
    const GeoSiteList(countryCode: 'ir', name: 'Iran', addresses: ['bmi.ir']),
  ]);
  final container = ProviderContainer(
    overrides: [
      secureStorageProvider.overrideWithValue(FakeSecureStorage()),
      geoSiteRepositoryProvider.overrideWithValue(fakeGeoSiteRepository(api)),
      connectionStateProvider.overrideWith(_Disconnected.new),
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
          home: const Scaffold(body: SplitTunnelScreen()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

double _opacityOf(WidgetTester tester, String tab) => tester
    .widget<Opacity>(
      find.ancestor(of: find.text(tab), matching: find.byType(Opacity)).first,
    )
    .opacity;

/// Whether the remote can move focus onto [tab].
bool _canFocus(WidgetTester tester, String tab) =>
    Focus.of(tester.element(find.text(tab))).canRequestFocus;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('only the exclude mode enables the Country tab', () {
    for (final mode in SplitTunnelMode.values) {
      final excludes = mode == SplitTunnelMode.excludeSelected;
      expect(SplitTunnelTab.country.isEnabledIn(mode), excludes);
      expect(SplitTunnelTab.addresses.isEnabledIn(mode), isTrue);
      expect(SplitTunnelTab.apps.isEnabledIn(mode), isTrue);
    }
  });

  for (final mode in [SplitTunnelMode.off, SplitTunnelMode.onlySelected]) {
    testWidgets('in ${mode.name} COUNTRIES shows, dimmed, and does not open', (
      tester,
    ) async {
      await _pump(tester, mode);
      expect(find.text('ADDRESSES'), findsOneWidget);
      expect(find.text('APPS'), findsOneWidget);
      expect(find.text('COUNTRIES'), findsOneWidget);
      expect(_opacityOf(tester, 'COUNTRIES'), lessThan(1));
      expect(_opacityOf(tester, 'APPS'), 1);
      expect(_canFocus(tester, 'COUNTRIES'), isFalse);
      expect(_canFocus(tester, 'APPS'), isTrue);

      await tester.tap(find.text('COUNTRIES'));
      await tester.pumpAndSettle();
      expect(find.byType(SplitTunnelGeoSitesTab), findsNothing);
      expect(find.byType(SplitTunnelAddressesTab), findsOneWidget);
    });
  }

  testWidgets('in exclude COUNTRIES is at full strength', (tester) async {
    await _pump(tester, SplitTunnelMode.excludeSelected);
    expect(_opacityOf(tester, 'COUNTRIES'), 1);
    expect(_canFocus(tester, 'COUNTRIES'), isTrue);
  });

  testWidgets('in exclude the COUNTRIES tab lists the countries', (
    tester,
  ) async {
    await _pump(tester, SplitTunnelMode.excludeSelected);
    await tester.tap(find.text('COUNTRIES'));
    await tester.pumpAndSettle();
    expect(find.byType(SplitTunnelGeoSitesTab), findsOneWidget);
    expect(find.text('Iran'), findsOneWidget);
  });

  testWidgets('leaving exclude on COUNTRIES goes back to ADDRESSES', (
    tester,
  ) async {
    final container = await _pump(tester, SplitTunnelMode.excludeSelected);
    await tester.tap(find.text('COUNTRIES'));
    await tester.pumpAndSettle();

    await container
        .read(splitTunnelProvider.notifier)
        .setMode(SplitTunnelMode.onlySelected);
    await tester.pumpAndSettle();

    expect(find.text('COUNTRIES'), findsOneWidget);
    expect(_opacityOf(tester, 'COUNTRIES'), lessThan(1));
    expect(find.byType(SplitTunnelGeoSitesTab), findsNothing);
    expect(find.byType(SplitTunnelAddressesTab), findsOneWidget);
  });

  testWidgets('in Persian the tab reads کشورها', (tester) async {
    await _pump(
      tester,
      SplitTunnelMode.excludeSelected,
      locale: const Locale('fa'),
    );
    expect(find.text('کشورها'), findsOneWidget);
  });
}
