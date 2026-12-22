// The story viewer: plays each story for its time, marks it seen, and
// sends likes, mutes, skips and opened links for the tip weights. Works
// with a TV remote too.

import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_bottom_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/story_fixtures.dart';

final _a = storyWithLook(
  StoryLook.yellow,
  splitTunnelTip,
  url: 'https://defyxvpn.com/x',
);
final _b = storyWithLook(StoryLook.grey, 'Safer. More private.');

String _stored(FakeSecureStorage storage) =>
    storage.values[storyMarksKey] ?? '';

Future<void> _pump(
  WidgetTester tester, {
  required FakeSecureStorage storage,
  RecordedTipEvents? events,
  Future<void> Function(String)? onOpenLink,
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    storyViewerHost(
      stories: [_a, _b],
      storage: storage,
      events: events?.events,
      onOpenLink: onOpenLink,
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('plays on by itself and marks each story seen', (tester) async {
    final storage = FakeSecureStorage();
    final events = RecordedTipEvents();
    await _pump(tester, storage: storage, events: events);
    expect(find.text(splitTunnelTip), findsOneWidget);
    expect(_stored(storage), contains(_a.id));

    await tester.pump(_a.duration + const Duration(milliseconds: 50));
    await tester.pump();
    expect(find.text('Safer. More private.'), findsOneWidget);
    expect(_stored(storage), contains(_b.id));
    // Played to its end: shown, not skipped.
    expect(events.names, ['tip_shown', 'tip_shown']);
  });

  testWidgets('a quick tap on the right skips; on the left goes back', (
    tester,
  ) async {
    final events = RecordedTipEvents();
    await _pump(tester, storage: FakeSecureStorage(), events: events);
    await tester.tapAt(const Offset(300, 400));
    await tester.pump();
    expect(find.text('Safer. More private.'), findsOneWidget);
    expect(events.names, ['tip_shown', 'tip_skipped', 'tip_shown']);

    await tester.tapAt(const Offset(40, 400));
    await tester.pump();
    expect(find.text(splitTunnelTip), findsOneWidget);
  });

  testWidgets(
    'the heart likes once and for good; a second tap changes nothing',
    (tester) async {
      final storage = FakeSecureStorage();
      final events = RecordedTipEvents();
      await _pump(tester, storage: storage, events: events);
      await tester.tap(find.bySemanticsLabel('Like'));
      await tester.pump();
      expect(events.names, contains('tip_liked'));
      expect(_stored(storage), contains('"liked":["${_a.id}"]'));

      await tester.tap(find.bySemanticsLabel('Like'));
      await tester.pump();
      expect(_stored(storage), contains('"liked":["${_a.id}"]'));
      expect(events.names.where((n) => n == 'tip_liked'), hasLength(1));
    },
  );

  testWidgets('the bell asks first; Yes mutes the story and moves on', (
    tester,
  ) async {
    final storage = FakeSecureStorage();
    final events = RecordedTipEvents();
    await _pump(tester, storage: storage, events: events);
    await tester.tap(find.bySemanticsLabel("Don't show similar stories"));
    await tester.pump();
    expect(find.text("Don't show similar stories?"), findsOneWidget);

    // Paused while asking.
    await tester.pump(_a.duration * 2);
    expect(find.text(splitTunnelTip), findsOneWidget);

    await tester.tap(find.text('CANCEL'));
    await tester.pump();
    expect(find.text("Don't show similar stories?"), findsNothing);
    expect(events.names, isNot(contains('tip_muted')));

    await tester.tap(find.bySemanticsLabel("Don't show similar stories"));
    await tester.pump();
    await tester.tap(find.text('YES!'));
    await tester.pump();
    expect(events.names, contains('tip_muted'));
    expect(_stored(storage), contains('"muted":["${_a.id}"]'));
    expect(find.text('Safer. More private.'), findsOneWidget);
  });

  testWidgets('Read more opens the link and counts it', (tester) async {
    final opened = <String>[];
    await _pump(
      tester,
      storage: FakeSecureStorage(),
      onOpenLink: (url) async => opened.add(url),
    );
    await tester.tap(find.text('READ MORE'));
    await tester.pump();
    expect(opened, ['https://defyxvpn.com/x']);

    // The second story has no link: no button.
    await tester.tapAt(const Offset(300, 400));
    await tester.pump();
    expect(find.text('READ MORE'), findsNothing);
  });

  testWidgets('TV: right and left page, down reaches the heart, up returns', (
    tester,
  ) async {
    final storage = FakeSecureStorage();
    await _pump(tester, storage: storage);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(find.text('Safer. More private.'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(find.text(splitTunnelTip), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(_stored(storage), contains('"liked":["${_a.id}"]'));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(find.text('Safer. More private.'), findsOneWidget);
    expect(find.byType(StoryBottomBar), findsOneWidget);
  });
}
