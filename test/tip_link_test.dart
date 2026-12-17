// Tip links: which links from api.json a tip may open, and the fields read.

import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/application/hints_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('safeTipLink', () {
    test('keeps absolute https links', () {
      expect(
        safeTipLink('https://t.me/defyxvpn_bot?start=cmp_spring_1'),
        'https://t.me/defyxvpn_bot?start=cmp_spring_1',
      );
      expect(safeTipLink('  https://defyxvpn.com/  '), 'https://defyxvpn.com/');
    });

    test('drops missing and empty links', () {
      expect(safeTipLink(null), isNull);
      expect(safeTipLink(''), isNull);
      expect(safeTipLink('   '), isNull);
    });

    test('drops links that are not https', () {
      for (final url in [
        'http://defyxvpn.com',
        'tg://resolve?domain=defyxvpn_bot',
        'intent://scan/#Intent;scheme=zxing;end',
        'javascript:alert(1)',
        'file:///etc/hosts',
        '/relative/path',
        't.me/defyxvpn_bot',
      ]) {
        expect(safeTipLink(url), isNull, reason: url);
      }
    });

    test(
      'keeps mail to one address at the company, with a subject or body',
      () {
        for (final url in [
          'mailto:info@unboundtech.de',
          'MAILTO:Info@UnboundTech.de',
          'mailto:support@defyxvpn.com?subject=Help%20please&body=Hi',
          'mailto:info@unboundtech.de?Subject=Hello',
        ]) {
          expect(safeTipLink(url), url, reason: url);
        }
        expect(
          safeTipLink('  mailto:info@unboundtech.de  '),
          'mailto:info@unboundtech.de',
        );
      },
    );

    test('drops mail to anyone else, to several, or with more fields', () {
      for (final url in [
        'mailto:support@example.com',
        'mailto:info@unboundtech.de.example.com',
        'mailto:info@unboundtech.de,someone@example.com',
        'mailto:info@unboundtech.de?cc=someone@example.com',
        'mailto:info@unboundtech.de?attach=/etc/hosts',
        'mailto:info@unboundtech.de?subject=%E0%A4%A',
        'mailto:',
        'mailto:info',
      ]) {
        expect(safeTipLink(url), isNull, reason: url);
      }
    });

    test('drops links without a host or with a user name', () {
      expect(safeTipLink('https://'), isNull);
      expect(safeTipLink('https:///path'), isNull);
      expect(safeTipLink('https://t.me@example.com/x'), isNull);
    });

    test('drops links that do not parse', () {
      expect(safeTipLink('https://[::1'), isNull);
    });
  });

  group('Hint.fromJson', () {
    test('reads the link and the Growth Center campaign', () {
      final hint = Hint.fromJson({
        'title': 'Premium',
        'desc': 'Get Premium in @defyxvpn_bot',
        'url': 'https://t.me/defyxvpn_bot?start=cmp_spring_1',
        'growth': 'cmp_spring',
      });
      expect(hint.url, 'https://t.me/defyxvpn_bot?start=cmp_spring_1');
      expect(hint.campaign, 'cmp_spring');
    });

    test('tips without them read as before', () {
      final hint = Hint.fromJson({'title': null, 'desc': 'Plain tip.'});
      expect(hint.message, 'Plain tip.');
      expect(hint.url, isNull);
      expect(hint.campaign, isNull);
    });
  });
}
