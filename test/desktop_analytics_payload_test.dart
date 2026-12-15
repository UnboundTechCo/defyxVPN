import 'package:defyx_vpn/core/telemetry/analytics/desktop_analytics_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, Object> paramsOf(Map<String, Object?> body) =>
      ((body['events'] as List).single as Map)['params'] as Map<String, Object>;

  test('every event carries the session fields', () {
    final body = DesktopAnalyticsPayload.build(
      clientId: 'c',
      sessionId: 42,
      name: 'connect',
    );
    expect(paramsOf(body), {'session_id': 42, 'engagement_time_msec': 100});
    expect(body.containsKey('user_id'), isFalse);
    expect(body.containsKey('device'), isFalse);
  });

  test('names and values are cut to the Measurement Protocol limits', () {
    final body = DesktopAnalyticsPayload.build(
      clientId: 'c',
      sessionId: 1,
      name: 'e' * 50,
      parameters: {'k' * 50: 'v' * 150, 'count': 7},
      userProperties: {'p': 'x' * 50},
    );
    final event = (body['events'] as List).single as Map;
    expect(event['name'], 'e' * 40);
    final params = paramsOf(body);
    expect(params['k' * 40], 'v' * 100);
    expect(params['count'], 7);
    expect(body['user_properties'], {
      'p': {'value': 'x' * 36},
    });
  });

  test('at most 23 parameters of the caller go out', () {
    final body = DesktopAnalyticsPayload.build(
      clientId: 'c',
      sessionId: 1,
      name: 'e',
      parameters: {for (var i = 0; i < 30; i++) 'p$i': i},
    );
    expect(paramsOf(body).length, 25);
  });

  test('errors lose IP addresses and the home folder', () {
    final text = DesktopAnalyticsPayload.describeError(
      Exception('failed 10.0.0.1 at /home/me/app  now'),
      home: '/home/me',
    );
    expect(text, 'Exception: failed <ip> at ~/app now');
  });

  test('a short OS version for Windows and Linux', () {
    expect(
      DesktopAnalyticsPayload.osVersion('"Windows 10 Pro" 10.0 (Build 19045)'),
      '10.0.19045',
    );
    expect(
      DesktopAnalyticsPayload.osVersion('Linux 6.5.0-14-generic #14 SMP'),
      '6.5.0-14-generic',
    );
  });
}
