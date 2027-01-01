import 'package:defyx_vpn/features/connection_methods/application/imported_methods.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/flowline_rig.dart';

final _now = DateTime.utc(2027, 1, 2);

Map<String, dynamic> _config(
  String label,
  String url, [
  Map<String, dynamic> extra = const {},
]) => flowlineMethod(label, {
  'kind': 'market',
  'steps': [
    {'url': url},
  ],
  ...extra,
});

List<Object?> _labels(List<dynamic> methods) => [
  for (final method in methods) (method as Map)['label'],
];

List<Object?> _added(
  List<Map<String, dynamic>> methods,
  List<Map<String, dynamic>> imported,
) => _labels(withImportedMethods(methods, imported, _now));

void main() {
  test('imported methods come first and are marked', () {
    final methods = withImportedMethods(
      [builtInMethod],
      [_config('Fast', 'https://a')],
      _now,
    );

    expect(_labels(methods), ['Fast', 'Built-in']);
    expect(_labels(importedMethodsOf(methods)), ['Fast']);
    expect(_labels(withoutImportedMethods(methods)), ['Built-in']);
  });

  test('one that has expired is left out', () {
    final imported = [
      _config('Over', 'https://a', {'expire_at': '2027-01-01T00:00:00Z'}),
      _config('Runs', 'https://b', {'expire_at': '2027-02-01T00:00:00Z'}),
    ];
    expect(_added([], imported), ['Runs']);
  });

  test("the account's own copy of the same config takes its place", () {
    final ofAccount = _config('Gold DE', 'https://new', {'planId': 7});
    final ofFile = _config('Gold DE', 'https://old', {'planId': '7'});
    final methods = withImportedMethods([ofAccount], [ofFile], _now);
    expect(methods, [ofAccount]);
  });

  test('two configs with one name both stay, the second renamed', () {
    final imported = [
      _config('Germany', 'https://a'),
      _config('germany', 'https://b'),
    ];
    expect(_added([builtInMethod], imported), [
      'Germany',
      'germany 2',
      'Built-in',
    ]);
    expect(_added([flowlineMethod('GERMANY')], imported), [
      'Germany 2',
      'germany 3',
      'GERMANY',
    ]);
  });

  test('a name loses its commas: the core gets the names with commas', () {
    expect(_added([], [_config(' 10 GB, 30 days ', 'https://a')]), [
      '10 GB 30 days',
    ]);
  });

  test('a file brought again replaces its config, and keeps the others', () {
    final before = [
      _config('A DE', 'https://a', {'planId': '1', 'country': 'DE'}),
      _config('A NL', 'https://b', {'planId': '1', 'country': 'NL'}),
      _config('B', 'https://c'),
    ];
    // The subscription has no server in the Netherlands any more.
    final again = _config('A DE', 'https://moved', {'planId': '1'});
    expect(withNewImports(before, [again]), [before.last, again]);
  });

  test('two servers of a plan in one country both stay', () {
    final germany = {'planId': '7', 'country': 'DE'};
    final imported = [
      _config('Gold DE', 'https://de1', germany),
      _config('Gold DE', 'https://de2', germany),
    ];
    expect(_added([], imported), ['Gold DE', 'Gold DE 2']);
  });
}
