// Which app builds a story is for, when it ends, and that bad values never
// drop the tip list.

import 'package:defyx_vpn/features/home/application/tip_tags.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 12, 27, 12);

bool _fits(
  Map<String, dynamic> fields, {
  String platform = 'android',
  int? build = 390,
}) => tipFits(
  Hint.fromJson({'desc': 'x', ...fields}),
  TipContext(platform: platform, build: build, language: 'fa', now: _now),
);

void main() {
  test('a build range limits the builds a tip shows on', () {
    bool on(int? build, Map<String, dynamic> audience) =>
        _fits({'audience': audience}, build: build);

    const above = {'min_build': 390};
    expect([389, 390, 391].map((b) => on(b, above)), [false, true, true]);
    const below = {'max_build': 390};
    expect([389, 390, 391].map((b) => on(b, below)), [true, true, false]);
    const exact = {'min_build': 390, 'max_build': 390};
    expect([389, 390, 391].map((b) => on(b, exact)), [false, true, false]);
    // A build that can't be read fits no limit.
    expect(on(null, above), isFalse);
    expect(on(null, below), isFalse);
    expect(on(null, const {}), isTrue);
  });

  test('an audience says the platforms itself, whatever the tags say', () {
    final fields = {
      'tags': ['platform:none', 'lang:fa'],
      'audience': {
        'platforms': ['android', 'ios'],
        'min_build': 390,
      },
    };
    expect(_fits(fields), isTrue);
    expect(_fits(fields, platform: 'ios'), isTrue);
    expect(_fits(fields, platform: 'windows'), isFalse);
    expect(_fits(fields, build: 389), isFalse);
    // The language tag still counts.
    expect(
      _fits({
        ...fields,
        'tags': ['platform:none', 'lang:ru'],
      }),
      isFalse,
    );
  });

  test('a tip is gone once its time is over, also from a kept copy', () {
    expect(_fits({'until': '2026-12-27T12:00:01.000Z'}), isTrue);
    expect(_fits({'until': '2026-12-27T12:00:00.000Z'}), isFalse);
    expect(_fits({'until': '2026-12-01T00:00:00.000Z'}), isFalse);
  });

  test('bad values are left out, the tip stays', () {
    final hint = Hint.fromJson({
      'desc': 'x',
      'audience': 'android',
      'until': 5,
      'emergency': 'yes',
    });
    expect(hint.audience, isNull);
    expect(hint.until, isNull);
    expect(hint.emergency, isFalse);
    expect(
      _fits({
        'audience': {'platforms': 3, 'min_build': '400'},
        'until': 'soon',
      }),
      isTrue,
    );
    expect(Hint.fromJson({'desc': 'x', 'emergency': true}).emergency, isTrue);
  });

  test('the new fields survive a round trip', () {
    final json = {
      'desc': 'x',
      'audience': {
        'platforms': ['ios'],
        'min_build': 390,
        'max_build': 400,
      },
      'until': '2027-01-27T00:00:00.000Z',
      'emergency': true,
    };
    final hint = Hint.fromJson(json);
    expect(Hint.fromJson(hint.toJson()), hint);
    expect(hint.audience!.toJson(), json['audience']);
  });
}
