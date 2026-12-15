import 'package:defyx_vpn/features/connection_methods/domain/method_section_models.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/features/settings/presentation/widgets/settings_group/settings_item_caption.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

SettingsItem _item({
  String? seller,
  List<String> features = const [],
  String? expireAt,
}) => SettingsItem(
  id: 'm',
  title: 'M',
  isEnabled: true,
  isAccessible: true,
  seller: seller,
  features: features,
  expireAt: expireAt,
);

String _iso(String text) => '\u2068$text\u2069';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final now = DateTime.utc(2030, 1, 1);

  test('no seller, features or end date: no caption', () {
    expect(methodCaption(_item(), now, l10n), isNull);
  });

  test('features, each isolated', () {
    expect(
      methodCaption(_item(features: ['FAST', 'UDP']), now, l10n),
      '${_iso('FAST')} · ${_iso('UDP')}',
    );
  });

  test('seller wins over features and is isolated twice', () {
    expect(
      methodCaption(_item(seller: 'Bob', features: ['FAST']), now, l10n),
      _iso('by ${_iso('Bob')}'),
    );
  });

  test('days left round to the nearest day, at least one', () {
    final soon = _item(expireAt: '2030-01-01T02:00:00Z');
    final later = _item(expireAt: '2030-01-03T13:00:00Z');
    expect(methodCaption(soon, now, l10n), _iso('1 day left'));
    expect(methodCaption(later, now, l10n), _iso('3 days left'));
  });

  test('an ended method says expired', () {
    final ended = _item(expireAt: '2029-12-31T00:00:00Z');
    expect(methodCaption(ended, now, l10n), _iso('Expired'));
  });

  test('section titles', () {
    expect(methodSectionTitle(MethodSection.premium, l10n), 'PREMIUM');
    expect(
      methodSectionTitle(MethodSection.builtIn, l10n),
      l10n.settingsMethodsBuiltIn,
    );
  });
}
