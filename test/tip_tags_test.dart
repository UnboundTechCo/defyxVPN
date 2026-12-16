// R2: the phone keeps the tips whose tags fit it, and puts `after_failure`
// tips first for a while after a failed connection.

import 'package:defyx_vpn/features/home/application/tip_tags.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 16, 12);

TipContext _context({
  String platform = 'android',
  String language = 'fa',
  DateTime? lastFailure,
}) => TipContext(
  platform: platform,
  language: language,
  lastFailure: lastFailure,
  now: _now,
);

Hint _tip(String message, [List<String>? tags]) =>
    Hint(message: message, tags: tags);

void main() {
  test('platform and language tags limit where a tip shows', () {
    expect(tipFits(null, _context()), isTrue);
    expect(tipFits(['platform:ios'], _context()), isFalse);
    expect(tipFits(['platform:ios', 'platform:android'], _context()), isTrue);
    expect(tipFits(['lang:ru'], _context()), isFalse);
    expect(tipFits(['platform:android', 'lang:fa'], _context()), isTrue);
    // An unknown tag never hides a tip.
    expect(tipFits(['someday:new'], _context()), isTrue);
  });

  test('after_failure tips come first only for a while after a failure', () {
    final tips = [
      _tip('a'),
      _tip('b', ['after_failure']),
      _tip('c', ['platform:ios']),
      _tip('d', ['after_failure', 'lang:fa']),
    ];
    String order(TipContext c) =>
        chooseTips(tips, c).map((t) => t.message).join();

    expect(order(_context()), 'abd');
    expect(
      order(_context(lastFailure: _now.subtract(const Duration(minutes: 2)))),
      'bda',
    );
    expect(
      order(_context(lastFailure: _now.subtract(tipFailureWindow))),
      'abd',
    );
  });

  test('tags are read from tips.json, a bad value dropped, not the tip', () {
    final hint = Hint.fromJson({
      'desc': 'Try another method',
      'tags': ['after_failure', 3, null],
    });
    expect(hint.tags, ['after_failure']);
    expect(Hint.fromJson({'desc': 'x', 'tags': 'oops'}).tags, isNull);
    expect(Hint.fromJson({'desc': 'x'}).tags, isNull);
  });
}
