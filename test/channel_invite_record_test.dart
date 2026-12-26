import 'package:defyx_vpn/app/bootstrap/channel_invite_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ChannelInviteRecord record;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    record = ChannelInviteRecord(await SharedPreferences.getInstance());
  });

  test('is not due on the first day, however often it connects', () async {
    expect(await record.isDue(DateTime(2026, 12, 26, 9)), isFalse);
    expect(await record.isDue(DateTime(2026, 12, 26, 23)), isFalse);
  });

  test('is due from the next day with a connection until shown', () async {
    await record.isDue(DateTime(2026, 12, 26));
    expect(await record.isDue(DateTime(2026, 12, 27)), isTrue);
    expect(await record.isDue(DateTime(2027, 1, 15)), isTrue);
    await record.markShown();
    expect(await record.isDue(DateTime(2027, 1, 16)), isFalse);
  });
}
