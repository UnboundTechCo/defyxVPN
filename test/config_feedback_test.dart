// The configuration feedback toast (Trello "Configuration Feedback"): asked
// 9 s after a connect and never while an ad shows, gone on disconnect or a change of configuration, an
// answer recorded in the background, and a switch that is on by default.
import 'package:defyx_vpn/features/settings/application/config_feedback_setting.dart';
import 'package:defyx_vpn/features/vpn/application/config_feedback.dart';
import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Prompt implements FeedbackPrompt {
  _Prompt(this.answer);
  final void Function(bool liked) answer;
  bool dismissed = false;
  @override
  void dismiss() => dismissed = true;
}

class _Harness {
  final prompts = <_Prompt>[];
  final answers = <(String, bool)>[];
  bool enabled = true;
  late final feedback = ConfigFeedback(
    show: (answer) {
      final prompt = _Prompt(answer);
      prompts.add(prompt);
      return prompt;
    },
    enabled: () => enabled,
    record: (method, liked) => answers.add((method, liked)),
  );
}

const _connected = ConnectionStatus.connected;

void main() {
  testWidgets('asks 9 seconds after the connect, not earlier', (tester) async {
    final h = _Harness();
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(milliseconds: 8900));
    expect(h.prompts, isEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    expect(h.prompts, hasLength(1));
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 20));
    expect(h.prompts, hasLength(1), reason: 'once per connection');
    h.feedback.close();
  });

  testWidgets('never asks while it is switched off', (tester) async {
    final h = _Harness()..enabled = false;
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 10));
    expect(h.prompts, isEmpty);
  });

  testWidgets('waits for the ad to go, but never less than 9 seconds', (
    tester,
  ) async {
    final h = _Harness();
    h.feedback.updateAd(showing: true);
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 30));
    expect(h.prompts, isEmpty, reason: 'an ad is up');
    h.feedback.updateAd(showing: false);
    expect(h.prompts, hasLength(1));

    h.feedback.updateAd(showing: true);
    h.feedback.update(_connected, 'XRAY');
    await tester.pump(const Duration(seconds: 2));
    h.feedback.updateAd(showing: false);
    expect(h.prompts, hasLength(1), reason: 'the 9 seconds are not over');
    await tester.pump(const Duration(seconds: 7));
    expect(h.prompts, hasLength(2));
    h.feedback.close();
  });

  testWidgets('a disconnect while an ad holds the question drops it', (
    tester,
  ) async {
    final h = _Harness();
    h.feedback.updateAd(showing: true);
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 10));
    h.feedback.update(ConnectionStatus.disconnected, '');
    h.feedback.updateAd(showing: false);
    expect(h.prompts, isEmpty);
  });

  testWidgets('a disconnect takes the question away, or cancels it', (
    tester,
  ) async {
    final h = _Harness();
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 3));
    h.feedback.update(ConnectionStatus.disconnecting, 'WARP');
    await tester.pump(const Duration(seconds: 10));
    expect(h.prompts, isEmpty);

    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 9));
    h.feedback.update(ConnectionStatus.disconnected, '');
    expect(h.prompts.single.dismissed, isTrue);
    expect(h.answers, isEmpty);
  });

  testWidgets('another configuration takes the question away', (tester) async {
    final h = _Harness();
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 9));
    // The user moves to the next config: the app connects again...
    h.feedback.update(ConnectionStatus.analyzing, 'WARP');
    expect(h.prompts.first.dismissed, isTrue);
    // ...or the label changes while the tunnel stays up.
    h.feedback.update(_connected, 'XRAY');
    await tester.pump(const Duration(seconds: 9));
    h.feedback.update(_connected, 'PSIPHON');
    expect(h.prompts[1].dismissed, isTrue);
    await tester.pump(const Duration(seconds: 9));
    expect(h.prompts, hasLength(3));
    h.feedback.close();
  });

  testWidgets('an answer is recorded for its configuration', (tester) async {
    final h = _Harness();
    h.feedback.update(_connected, 'WARP');
    await tester.pump(const Duration(seconds: 9));
    h.prompts.single.answer(false);
    expect(h.answers, [('WARP', false)]);
    h.feedback.update(ConnectionStatus.disconnected, '');
    expect(h.prompts.single.dismissed, isFalse, reason: 'already gone');
  });

  test('the switch is on by default and keeps the choice', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(configFeedbackSettingProvider), isTrue);
    await container
        .read(configFeedbackSettingProvider.notifier)
        .setEnabled(false);
    final again = ProviderContainer();
    addTearDown(again.dispose);
    again.read(configFeedbackSettingProvider);
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
    expect(again.read(configFeedbackSettingProvider), isFalse);
  });
}
