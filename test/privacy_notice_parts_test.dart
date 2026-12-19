import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_record.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('PrivacyNoticeStyle.maxDialogHeight', () {
    test('three quarters of a mid-size screen', () {
      expect(PrivacyNoticeStyle.maxDialogHeight(700), 525);
    });

    test('never taller than 600', () {
      expect(PrivacyNoticeStyle.maxDialogHeight(1200), 600);
    });

    test('short screens get a floor of 460, or 90% if less', () {
      expect(PrivacyNoticeStyle.maxDialogHeight(560), 460);
      expect(PrivacyNoticeStyle.maxDialogHeight(400), 360);
    });
  });

  test('bodySize scales with width between 13.5 and 16', () {
    expect(PrivacyNoticeStyle.bodySize(375), 14);
    expect(PrivacyNoticeStyle.bodySize(300), 13.5);
    expect(PrivacyNoticeStyle.bodySize(1000), 16);
  });

  group('PrivacyNoticeRecord', () {
    test('the key is unchanged', () {
      expect(PrivacyNoticeRecord.versionKey, 'privacy_notice_version');
    });

    test('an older accepted version is not current', () async {
      SharedPreferences.setMockInitialValues({'privacy_notice_version': 2});
      expect(await PrivacyNoticeRecord.hasAcceptedCurrent(), isFalse);
    });

    test('markAccepted stores the current version', () async {
      SharedPreferences.setMockInitialValues({});
      await PrivacyNoticeRecord.markAccepted();
      expect(await PrivacyNoticeRecord.hasAcceptedCurrent(), isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getInt('privacy_notice_version'),
        PrivacyNoticeRecord.version,
      );
    });
  });
}
