import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/platform/haptics_provider.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/features/home/application/tip_events.dart';
import 'package:defyx_vpn/features/stories/application/story_media_loader.dart';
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

/// As long as the text of Figma Story#5: three paragraphs, 440 letters.
const internetReport =
    'Despite some improvement over the past two days, slow connections, '
    'high latency and signs of extensive internet filtering persist in many '
    'places.\n\n'
    'Over the past week, many more connections than usual were reset or timed '
    'out without a clear reason. The share went down a little over the latest '
    'two days, but it is still well above the average of other countries.\n\n'
    'Some connections were interrupted right after they were established, far '
    'more often than elsewhere. This pattern is what extensive firewall '
    'filtering looks like from the outside.';

/// Storage of a user who has held a story once, so no "Hold to pause"
/// hint shows (as in the goldens, taken before the hint existed).
FakeSecureStorage storageWithPauseLearned() =>
    FakeSecureStorage()
      ..values[storyMarksKey] = jsonEncode({'pauseLearned': true});

/// The events a viewer sends, by name, for tests to read.
class RecordedTipEvents {
  final List<(String, Map<String, String>)> sent = [];

  late final events = TipEvents(
    log: (name, params) => sent.add((name, params)),
  );

  List<String> get names => [for (final (name, _) in sent) name];
}

/// Haptic Feedback switched [on] or off, without stored preferences.
class FakeHaptics extends Notifier<bool> implements HapticsNotifier {
  FakeHaptics({this.on = true});

  final bool on;

  @override
  bool build() => on;

  @override
  Future<void> setEnabled(bool enabled) async => state = enabled;
}

/// [StoryViewer] on a 393×852 phone in [language], with [storage] as the
/// device's storage and any provider [overrides] (story media, video).
Widget storyViewerHost({
  required List<Story> stories,
  required FakeSecureStorage storage,
  TipEvents? events,
  String language = 'en',
  int start = 0,
  bool haptics = true,
  Future<void> Function(String url)? onOpenLink,
  List<Override> overrides = const [],
}) => ProviderScope(
  overrides: [
    secureStorageProvider.overrideWithValue(storage),
    hapticsProvider.overrideWith(() => FakeHaptics(on: haptics)),
    ...overrides,
  ],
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

/// Story media for tests: [files] by address, null for the rest; never
/// resolves for [stalled] addresses. Records what was asked for.
class FakeStoryMedia implements StoryMediaSource {
  FakeStoryMedia({this.files = const {}, this.stalled = const {}});

  final Map<String, File> files;
  final Set<String> stalled;
  final List<String> asked = [];

  @override
  Future<File?> load(String url) {
    asked.add(url);
    if (stalled.contains(url)) return Completer<File?>().future;
    return Future.value(files[url]);
  }
}
