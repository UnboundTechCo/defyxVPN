import 'package:defyx_vpn/features/split_tunnel/domain/popular_apps.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The catalog is spread over several files; the app lists the apps in this
  // order, which must not change by accident.
  test('popular apps keep their order', () {
    expect(popularApps.map((app) => app.id), [
      'telegram',
      'instagram',
      'whatsapp',
      'whatsappbusiness',
      'youtube',
      'x',
      'tiktok',
      'facebook',
      'snapchat',
      'discord',
      'chatgpt',
      'gemini',
      'claude',
      'grok',
      'copilot',
      'perplexity',
      'deepseek',
      'netflix',
      'spotify',
      'soundcloud',
      'applemusic',
      'appletv',
      'primevideo',
      'disneyplus',
      'hbomax',
      'twitch',
      'deezer',
      'appstore',
      'trello',
      'trustwallet',
    ]);
  });
}
