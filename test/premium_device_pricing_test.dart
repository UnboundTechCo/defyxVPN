// Premium plans sold per device, as the backend lists them for the bot, the
// Mini App and the app: each device count's data and price, and what the
// app shows and charges for them.
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/data/plans_price.dart';
import 'package:defyx_vpn/features/premium/presentation/widgets/plan_quote_text.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _option(int devices, num gb, num price, num abroad) => {
  'devices': devices,
  'percent': 40,
  'data_volume_gb': gb,
  'price': price,
  'international_price': abroad,
  'regular_price': price,
  'regular_international_price': abroad,
};

final _pricing = {
  'options': [_option(1, 20, 4, 6), _option(2, 40, 6.5, 9.75)],
  'price_range': {'min': 4, 'max': 6.5},
  'international_price_range': {'min': 6, 'max': 9.75},
};

PlansResponse _plan([Map<String, Object?> extra = const {}]) =>
    PlansResponse.fromJson({
      'id': 7,
      'name': 'Gold',
      'description': 'Fast',
      'duration_days': 90,
      'bandwidth_limit': 40,
      'price': 10,
      'international_price_multiplier': 1.5,
      ...extra,
    });

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final fa = lookupAppLocalizations(const Locale('fa'));

  test('a plan reads its device counts, fewest first', () {
    final options = _plan({'device_pricing': _pricing}).devicePricing!.options;
    expect(options.map((o) => o.devices), [1, 2]);
    expect(options[1].dataVolumeGb, 40.0);
    expect(options[1].price, 6.5);
    expect(options[1].internationalPrice, 9.75);
  });

  test('a plan without device pricing is sold whole, as before', () {
    final plan = _plan();
    expect(plan.devicePricing, isNull);
    expect(plan.toJson().containsKey('device_pricing'), isFalse);
  });

  test('malformed or empty device pricing sells the plan whole', () {
    for (final pricing in [
      null,
      'five',
      {'options': []},
      {
        'options': [
          {'devices': 'two'},
        ],
      },
    ]) {
      expect(_plan({'device_pricing': pricing}).devicePricing, isNull);
    }
  });

  group('PlanQuote', () {
    final perDevice = _plan({'device_pricing': _pricing});
    final two = perDevice.devicePricing!.options[1];

    test('a whole plan costs its price, abroad times the multiplier', () {
      expect(PlanQuote.of(_plan(), inIran: true).isRange, isFalse);
      expect(PlanQuote.of(_plan(), inIran: true).min, 10);
      expect(PlanQuote.of(_plan(), inIran: false).min, 15);
    });

    test('a plan sold per device costs a range until a count is picked', () {
      final home = PlanQuote.of(perDevice, inIran: true);
      expect((home.min, home.max), (4, 6.5));
      final abroad = PlanQuote.of(perDevice, inIran: false);
      expect((abroad.min, abroad.max), (6, 9.75));
      expect(home.text(en), '4.00 – 6.50 Credits');
      expect(home.text(fa), '4.00 تا 6.50 اعتبار');
    });

    test('a picked count costs its own price', () {
      expect(
        PlanQuote.of(perDevice, inIran: true, option: two).text(en),
        '6.50 Credits',
      );
      expect(PlanQuote.of(perDevice, inIran: false, option: two).min, 9.75);
    });
  });

  test('a device count names its devices and its data', () {
    final options = _plan({
      'device_pricing': {
        'options': [
          _option(1, 12.5, 1, 1),
          _option(3, 16.67, 2, 2),
          _option(5, 0, 3, 3),
          _option(7, 1140, 4, 4),
          _option(9, 12345.25, 5, 5),
        ],
      },
    }).devicePricing!.options;
    expect(options.map((o) => o.devicesText(en)), [
      '1 device',
      '3 devices',
      '5 devices',
      '7 devices',
      '9 devices',
    ]);
    expect(options.map((o) => o.volumeText(en)), [
      '12.5 GB',
      '16.67 GB',
      'Unlimited',
      '1,140 GB',
      '12,345.25 GB',
    ]);
    expect(options.first.volumeText(fa), '12.5 گیگ');
    expect(
      _plan({
        'device_pricing': _pricing,
      }).devicePricing!.options.first.volumeText(en),
      '20 GB',
    );
  });
}
