import 'package:defyx_vpn/features/support/data/assistant_chat_api.dart';
import 'package:defyx_vpn/features/support/domain/chat_device.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatDevice', () {
    test('keeps what the assistant accepts', () {
      final device = ChatDevice(
        platform: 'android',
        osVersion: ' 14 ',
        appVersion: '5.16.8',
      );
      expect(device.toJson(), {
        'platform': 'android',
        'osVersion': '14',
        'appVersion': '5.16.8',
      });
    });

    test('takes the short versions every platform reports', () {
      for (final version in ['18.2', '13.6.1', '10.0.26100', '24.04']) {
        expect(ChatDevice(osVersion: version).osVersion, version);
      }
    });

    test('leaves out what would not pass, rather than sending it', () {
      final device = ChatDevice(
        platform: 'fuchsia',
        osVersion: 'Windows 11 Pro',
        appVersion: '1' * 41,
      );
      expect(device.toJson(), isEmpty);
      expect(ChatDevice(osVersion: '').toJson(), isEmpty);
      expect(ChatDevice().toJson(), isEmpty);
    });
  });

  group('messageBody', () {
    test('carries the device with the message', () {
      final body = messageBody(
        'r1',
        'وصل نمیشه',
        ChatDevice(platform: 'ios', appVersion: '5.16.8'),
      );
      expect(body, {
        'requestId': 'r1',
        'message': 'وصل نمیشه',
        'device': {'platform': 'ios', 'appVersion': '5.16.8'},
        'shareDetails': true,
        'training': true,
      });
    });

    test('sends no device when nothing about it is known', () {
      const body = {
        'requestId': 'r1',
        'message': 'Hi',
        'shareDetails': true,
        'training': true,
      };
      expect(messageBody('r1', 'Hi', ChatDevice()), body);
      expect(messageBody('r1', 'Hi', null), body);
    });
  });
}
