// The buttons at the bottom of a story: where they are, and a like that
// stays.

import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:defyx_vpn/features/stories/presentation/widgets/story_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/story_fixtures.dart';

final _a = storyWithLook(
  StoryLook.yellow,
  splitTunnelTip,
  url: 'https://defyxvpn.com/x',
);
final _b = storyWithLook(StoryLook.grey, 'Safer. More private.');

Future<void> _pump(
  WidgetTester tester, {
  required FakeSecureStorage storage,
  RecordedTipEvents? events,
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    storyViewerHost(
      stories: [_a, _b],
      storage: storage,
      events: events?.events,
      language: language,
    ),
  );
  await tester.pump();
}

void main() {
  testWidgets('a liked story opened again still shows its like and can\'t be '
      'liked again', (tester) async {
    final storage = FakeSecureStorage();
    await _pump(tester, storage: storage);
    await tester.tap(find.bySemanticsLabel('Like'));
    await tester.pump();

    // Later, from the archive.
    await tester.pumpWidget(const SizedBox());
    final events = RecordedTipEvents();
    await _pump(tester, storage: storage, events: events);
    await tester.pump();
    StoryCircleButton heart() => tester.widget<StoryCircleButton>(
      find.byWidgetPredicate(
        (w) => w is StoryCircleButton && w.color == StoryCircleButton.likeColor,
      ),
    );
    expect(heart().selected, isTrue);
    expect(heart().icon, 'story_like_filled');
    await tester.tap(find.bySemanticsLabel('Like'));
    await tester.pump();
    expect(heart().selected, isTrue);
    expect(events.names, isNot(contains('tip_liked')));
  });

  for (final language in ['en', 'fa']) {
    testWidgets('the bell is on the left, the heart on the right and Read '
        'more in the middle, $language', (tester) async {
      await _pump(tester, storage: FakeSecureStorage(), language: language);
      Rect button(Color color) => tester.getRect(
        find.byWidgetPredicate(
          (w) => w is StoryCircleButton && w.color == color,
        ),
      );
      final bell = button(StoryCircleButton.muteColor);
      final heart = button(StoryCircleButton.likeColor);
      final readMore = tester.getRect(find.byType(StoryReadMoreButton));
      expect(bell.left, closeTo(24, 0.5));
      expect(heart.right, closeTo(393 - 24, 0.5));
      expect(readMore.center.dx, closeTo(393 / 2, 0.5));
      expect(readMore.left, greaterThan(bell.right));
      expect(readMore.right, lessThan(heart.left));

      // Without a link they keep their places.
      await tester.tapAt(const Offset(300, 400));
      await tester.pump();
      expect(find.byType(StoryReadMoreButton), findsNothing);
      expect(button(StoryCircleButton.muteColor), bell);
      expect(button(StoryCircleButton.likeColor), heart);
    });
  }
}
