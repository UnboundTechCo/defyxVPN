import 'package:defyx_vpn/features/connection_methods/application/flowline_saver.dart';
import 'package:defyx_vpn/features/notifications/application/notification_marks.dart';
import 'package:defyx_vpn/features/notifications/application/notifications_provider.dart';
import 'package:defyx_vpn/features/notifications/domain/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> entry(String id, {Object? translate, String? sentAt}) => {
  'id': id,
  'title': 'Title $id',
  'body': 'Body $id',
  'translate': ?translate,
  'sentAt': sentAt ?? '2026-12-18T10:00:00.000Z',
  'expiresAt': '2026-12-20T10:00:00.000Z',
};

void main() {
  final now = DateTime.utc(2026, 12, 19);

  group('AppNotification', () {
    test('reads an entry in the app language, falling back to English', () {
      final json = entry(
        '1',
        translate: {
          'fa': {'title': 'سلام', 'body': 'یه خبر داریم'},
        },
      );
      final fa = AppNotification.fromJson(json, 'fa')!;
      expect(fa.title, 'سلام');
      expect(fa.body, 'یه خبر داریم');
      expect(AppNotification.fromJson(json, 'ru')!.title, 'Title 1');
    });

    test('takes an empty translate list (from PHP) as no translation', () {
      final n = AppNotification.fromJson(entry('1', translate: []), 'fa');
      expect(n!.body, 'Body 1');
    });

    test('skips broken entries and keeps the rest', () {
      final list = AppNotification.listFrom([
        entry('1'),
        {'id': 2, 'body': 'x'},
        {...entry('3'), 'expiresAt': 'soon'},
        'junk',
      ], 'en');
      expect(list.map((n) => n.id), ['1']);
      expect(AppNotification.listFrom({'not': 'a list'}, 'en'), isEmpty);
    });

    test('keeps a link only when there is one', () {
      expect(AppNotification.fromJson(entry('1'), 'en')!.url, isNull);
      final withUrl = {...entry('1'), 'url': 'https://defyxvpn.com'};
      expect(
        AppNotification.fromJson(withUrl, 'en')!.url,
        'https://defyxvpn.com',
      );
    });
  });

  group('nextNotification', () {
    final list = AppNotification.listFrom([
      entry('old', sentAt: '2026-12-17T10:00:00.000Z'),
      entry('new', sentAt: '2026-12-18T10:00:00.000Z'),
      {...entry('gone'), 'expiresAt': '2026-12-18T12:00:00.000Z'},
    ], 'en');

    test('is the newest live one not seen yet', () {
      expect(nextNotification(list, {}, now)!.id, 'new');
      expect(nextNotification(list, {'new'}, now)!.id, 'old');
      expect(nextNotification(list, {'new', 'old'}, now), isNull);
    });
  });

  test('keepNewest drops the oldest ids', () {
    expect(keepNewest({'a', 'b', 'c'}, 2), {'b', 'c'});
    expect(keepNewest({'a'}, 2), {'a'});
  });

  test('a flowline without notifications saves none', () {
    expect(FlowlineSaver.notificationsOf({'flowLine': []}), isEmpty);
    expect(FlowlineSaver.notificationsOf({'notifications': {}}), isEmpty);
    expect(
      FlowlineSaver.notificationsOf({
        'notifications': [entry('1')],
      }),
      hasLength(1),
    );
  });
}
