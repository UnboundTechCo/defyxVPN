import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/tips/tip_events.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/story_viewer.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'fake_secure_storage.dart';

/// A story with [text] whose campaign gives it [look], so a test can show
/// each look.
Story storyWithLook(StoryLook look, String text, {String? url}) {
  for (var i = 0; ; i++) {
    final campaign = 'test-$i';
    if (StoryLook.forId(campaign) == look) {
      return Story(Hint(message: text, campaign: campaign, url: url));
    }
  }
}

const splitTunnelTip =
    'If a site works better without the VPN, choose Exclude selected in '
    'Split tunnel and add its domain in the Addresses tab.';

/// The events a viewer sends, by name, for tests to read.
class RecordedTipEvents {
  final List<(String, Map<String, String>)> sent = [];

  late final events = TipEvents(
    log: (name, params) => sent.add((name, params)),
  );

  List<String> get names => [for (final (name, _) in sent) name];
}

/// [StoryViewer] on a 393×852 phone in [language], with [storage] as the
/// device's storage.
Widget storyViewerHost({
  required List<Story> stories,
  required FakeSecureStorage storage,
  TipEvents? events,
  String language = 'en',
  int start = 0,
  Future<void> Function(String url)? onOpenLink,
}) => ProviderScope(
  overrides: [secureStorageProvider.overrideWithValue(storage)],
  child: ScreenUtilInit(
    designSize: const Size(393, 852),
    builder: (_, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: StoryViewer(
        stories: stories,
        initialIndex: start,
        tipEvents: events ?? TipEvents(log: (_, _) {}),
        onOpenLink: onOpenLink ?? (_) async {},
      ),
    ),
  ),
);
