import 'package:defyx_vpn/app/bootstrap/channel_invite_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('is due on a new install until shown', () async {
    SharedPreferences.setMockInitialValues({});
    final record = ChannelInviteRecord(await SharedPreferences.getInstance());
    expect(record.isDue, isTrue);
    await record.markShown();
    expect(record.isDue, isFalse);
  });

  test('is not due after an update when it was shown before', () async {
    SharedPreferences.setMockInitialValues({
      'channel_invite_first_day': '2026-12-26',
      'channel_invite_shown': true,
    });
    final record = ChannelInviteRecord(await SharedPreferences.getInstance());
    expect(record.isDue, isFalse);
  });
}
