import 'package:defyx_vpn/core/logging/log.dart';
import 'package:defyx_vpn/core/logging/log_redactor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('redactLog', () {
    test('hides the account name in home folders', () {
      expect(
        redactLog(
          'msg="Cache directory set" path="/Users/alex/Library/Group '
          'Containers/group.example/defyx"',
        ),
        allOf(
          contains('path="/Users/[USER]/Library/Group Containers/'),
          isNot(contains('alex')),
        ),
      );
      expect(
        redactLog('cache /home/sam/.cache/defyx'),
        contains('/home/[USER]/'),
      );
      expect(
        redactLog(r'cache C:\Users\Sara Ahmadi\AppData'),
        r'cache C:\Users\[USER]\AppData',
      );
    });

    test('hides the names a tunnel DNS error looked up', () {
      final line = redactLog(
        'msg="Tunnel: ERROR[0120] [3974827556 10.0s] dns: exchange failed '
        'for 21-courier.push.apple.com. IN A: context deadline exceeded"',
      );
      expect(line, isNot(contains('apple')));
      expect(line, contains('dns: exchange failed for [HOST]. IN A:'));
    });

    test('hides the home network a reverse lookup names', () {
      final line = redactLog(
        'dns: exchange failed for '
        'lb._dns-sd._udp.0.178.168.192.in-addr.arpa. IN PTR: timeout',
      );
      expect(line, isNot(contains('178.168')));
      expect(line, contains('exchange failed for [HOST]. IN PTR'));
    });

    test('keeps the lines support needs', () {
      for (final line in [
        '18:13:39: msg="Tunnel unchanged, keeping it"',
        '[INFO] App Version: 6.7.1+374',
        'Data: Config item: 4/4',
        '18:11:48: msg="Tun MTU 4064"',
      ]) {
        expect(redactLog(line), line);
      }
    });

    test('running it again changes nothing', () {
      const raw = 'dial 185.12.34.56:443 from /Users/alex via edge.cdn.net';
      final once = redactLog(raw);
      expect(redactLog(once), once);
    });
  });

  test('the log stores lines redacted, for screen and Copy Logs', () {
    addTearDown(Log().clearLogs);
    Log().addLog('dns: exchange failed for mail.example.com\npath /Users/alex');
    final logs = Log().getLogs();
    expect(logs, isNot(contains('example.com')));
    expect(logs, isNot(contains('alex')));
    expect(logs, contains('/Users/[USER]'));
  });
}
