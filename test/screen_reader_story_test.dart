// A story as VoiceOver and TalkBack read it: others tap its left or right
// side, which a screen reader can't.
import 'package:defyx_vpn/features/stories/domain/story.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_secure_storage.dart';
import 'helpers/screen_reader.dart';
import 'helpers/story_fixtures.dart';

void main() {
  testWidgets('goes to the next story and back', (tester) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const second = 'Safer. More private.';
    await tester.pumpWidget(
      storyViewerHost(
        stories: [
          storyWithLook(StoryLook.yellow, splitTunnelTip),
          storyWithLook(StoryLook.grey, second),
        ],
        storage: FakeSecureStorage(),
      ),
    );
    await tester.pump();
    expect(namelessControls(tester), isEmpty);
    expect(deadButtons(tester), isEmpty);

    press(tester, 'Next story');
    await tester.pump();
    expect(find.text(second), findsOneWidget);

    chooseAction(tester, 'Next story', 'Previous story');
    await tester.pump();
    expect(find.text(splitTunnelTip), findsOneWidget);
  });
}
