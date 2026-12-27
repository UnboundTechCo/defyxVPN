import 'dart:convert';

import 'package:defyx_vpn/features/home/data/models/app_api_response.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/features/premium/data/dtos/balance_dto.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:flutter_test/flutter_test.dart';

// Pins what the freezed and json_serializable output does for the app's
// models, so regenerating them with newer generators can't change it:
// JSON keys, nulls written for missing optional fields, number conversion,
// deep equality, copyWith, toString and the error for a missing field.

const _flowLineJson = {
  'enabled': true,
  'type': 'warp',
  'provider': 'cf',
  'endpoint': '1.2.3.4:500',
  'dns': null,
  'scanner': true,
  'scanner_type': 'fast',
  'scanner_timeout': 30,
  'psiphon': false,
  'psiphon_country': 'DE',
  'gool': null,
  'url': null,
};

Map<String, dynamic> _appJson() => {
  'version': {
    'github': '1.2.0',
    'testFlight': '1.2.1',
    'appleStore': '1.1.0',
    'googlePlay': '1.2.0',
    'microsoftStore': '1.0.9',
  },
  'forceUpdate': {'android': true, 'ios': false},
  'changeLog': {
    '1.2.0': ['Faster connect', 'Fixes'],
  },
  'flowLine': {
    'startLine': 2,
    'flowLine': [_flowLineJson],
  },
  'testUrls': ['https://a.example', 'https://b.example'],
  'tips': [
    {
      'title': 'Tip',
      'desc': 'Hello',
      'translate': {
        'fa': {'title': null, 'desc': 'سلام'},
      },
      'url': null,
      'growth': null,
      'tags': null,
      'story': {'image': 'https://cdn.example/p.webp', 'background': '#101010'},
      'topic': {
        'id': 'tutorials',
        'name': 'Tutorials',
        'translate': {'fa': 'آموزش'},
      },
      'audience': {
        'platforms': ['android'],
        'min_build': 390,
      },
      'until': '2027-01-27T00:00:00.000Z',
      'emergency': true,
    },
  ],
};

Map<String, dynamic> _roundTrip(Object model) =>
    jsonDecode(jsonEncode(model)) as Map<String, dynamic>;

void main() {
  test('AppApiResponse round-trips through JSON with the same keys', () {
    final json = _appJson();
    final response = AppApiResponse.fromJson(json);
    expect(response.version.testFlight, '1.2.1');
    expect(response.forceUpdate, {'android': true, 'ios': false});
    expect(response.flowLine.flowLine.single.scannerType, 'fast');
    expect(response.tips!.single.message, 'Hello');
    expect(_roundTrip(response), json);
  });

  test('missing optional fields are written back as null', () {
    final element = FlowLineElement.fromJson({
      'enabled': false,
      'type': 't',
      'provider': 'p',
    });
    expect(element.toJson(), {
      'enabled': false,
      'type': 't',
      'provider': 'p',
      'endpoint': null,
      'dns': null,
      'scanner': null,
      'scanner_type': null,
      'scanner_timeout': null,
      'psiphon': null,
      'psiphon_country': null,
      'gool': null,
      'url': null,
    });
    final json = _appJson()..remove('tips');
    expect(_roundTrip(AppApiResponse.fromJson(json)), {...json, 'tips': null});
  });

  test('equal JSON gives equal models with equal hash codes', () {
    final a = AppApiResponse.fromJson(_appJson());
    final b = AppApiResponse.fromJson(_appJson());
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    final changed = a.copyWith(testUrls: ['https://c.example']);
    expect(changed == a, isFalse);
    expect(changed.version, same(a.version));
  });

  test('copyWith changes one field and can set a nullable one to null', () {
    final element = FlowLineElement.fromJson(_flowLineJson);
    final copy = element.copyWith(endpoint: null, scannerTimeout: 5);
    expect(copy.endpoint, isNull);
    expect(copy.scannerTimeout, 5);
    expect(copy.provider, 'cf');
  });

  test('toString lists the fields by their Dart names', () {
    expect(
      const Version(
        github: 'g',
        testFlight: 't',
        appleStore: 'a',
        googlePlay: 'p',
        microsoftStore: 'm',
      ).toString(),
      'Version(github: g, testFlight: t, appleStore: a, googlePlay: p, '
      'microsoftStore: m)',
    );
    expect(
      const HintTranslation(desc: 'd').toString(),
      'HintTranslation(title: null, desc: d)',
    );
  });

  test('whole numbers are read as doubles where the field is a double', () {
    expect(BalanceResponse.fromJson({'balance': 5}).balance, 5.0);
    final plan = PlansResponse.fromJson({
      'id': 1,
      'name': 'n',
      'description': 'd',
      'duration_days': 30,
      'bandwidth_limit': 10,
      'price': 3,
      'international_price_multiplier': 2,
    });
    expect(plan.price, isA<double>());
    expect(plan.internationalPriceMultiplier, 2.0);
    expect(BalanceResponse.fromJson({'balance': 5}).toJson(), {'balance': 5.0});
  });

  test('Hint keeps its translations as raw JSON', () {
    final hint = Hint.fromJson(_appJson()['tips'][0] as Map<String, dynamic>);
    final fa = HintTranslation.fromJson(
      hint.translate!['fa'] as Map<String, dynamic>,
    );
    expect(fa.desc, 'سلام');
    expect(fa.title, isNull);
  });

  test('a missing required field throws a TypeError', () {
    expect(
      () => FlowLineElement.fromJson({'type': 't', 'provider': 'p'}),
      throwsA(isA<TypeError>()),
    );
    expect(() => Hint.fromJson({'title': 'x'}), throwsA(isA<TypeError>()));
    expect(
      () => PlansListResponse.fromJson({'configs': null}),
      throwsA(isA<TypeError>()),
    );
  });
}
