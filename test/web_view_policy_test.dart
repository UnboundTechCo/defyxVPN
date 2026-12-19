import 'package:defyx_vpn/shared/web_view/web_view_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final hosts = webViewDefaultHosts('https://donate.defyxvpn.com/');

  WebViewNavigation go(String url, {bool isMainFrame = true}) =>
      webViewNavigation(Uri.parse(url), isMainFrame: isMainFrame, hosts: hosts);

  test('allowed pages stay in the web view', () {
    expect(go('https://donate.defyxvpn.com/x'), WebViewNavigation.stay);
    expect(go('https://unboundtech.de/privacy'), WebViewNavigation.stay);
  });

  test('frames may load other https sites', () {
    expect(
      go('https://pay.example.com/form', isMainFrame: false),
      WebViewNavigation.stay,
    );
  });

  test('other web, mail and phone links open outside', () {
    expect(go('https://example.com/'), WebViewNavigation.openOutside);
    expect(go('http://donate.defyxvpn.com/'), WebViewNavigation.openOutside);
    expect(go('mailto:a@b.c'), WebViewNavigation.openOutside);
    expect(go('tel:123'), WebViewNavigation.openOutside);
  });

  test('other schemes are refused, in frames too', () {
    expect(go('intent://x#Intent;end'), WebViewNavigation.refuse);
    expect(go('javascript:alert(1)'), WebViewNavigation.refuse);
    expect(go('file:///etc/hosts'), WebViewNavigation.refuse);
    expect(
      go('http://example.com/', isMainFrame: false),
      WebViewNavigation.refuse,
    );
  });
}
