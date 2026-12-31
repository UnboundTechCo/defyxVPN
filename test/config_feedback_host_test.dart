// The feedback toast on screen: it comes 9 s after a connect, not under
// another page or while an ad shows, and goes after 5 s; a tap on Like takes
// it away at once, and a disconnect or another config an unanswered one.
import 'dart:async';

import 'package:defyx_vpn/features/vpn/application/connection_state_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/config_feedback_rig.dart';
import 'helpers/recorded_analytics.dart';

final _en = AppLocalizationsEn();

void main() {
  testWidgets('Like takes the toast away at once', (tester) async {
    await pumpConfigFeedback(tester);
    await tester.pump(const Duration(seconds: 8));
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    await tester.tap(feedbackLike);
    await tester.pump();
    expect(
      find.text(_en.configFeedbackQuestion),
      findsNothing,
      reason: 'gone in the next frame, without an animation',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('Dislike and Like are icons, in that order, side by side and '
      'named for screen readers', (tester) async {
    await pumpConfigFeedback(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackLike.toUpperCase()), findsNothing);
    expect(find.text(_en.configFeedbackDislike.toUpperCase()), findsNothing);
    expect(find.bySemanticsLabel(_en.configFeedbackLike), findsOneWidget);
    expect(find.bySemanticsLabel(_en.configFeedbackDislike), findsOneWidget);
    final like = tester.getCenter(feedbackLike);
    final dislike = tester.getCenter(feedbackDislike);
    expect(like.dy, dislike.dy);
    expect(dislike.dx, lessThan(like.dx));
    await feedbackTimesOut(tester);
  });

  testWidgets('no question while an ad shows; it comes once the ad is gone', (
    tester,
  ) async {
    final adShowing = ValueNotifier(true);
    await pumpConfigFeedback(tester, adShowing: adShowing);
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
    adShowing.value = false;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    await feedbackTimesOut(tester);
  });

  // The core reports a move to another config of the same group as
  // connecting, then connected, with the label unchanged.
  testWidgets('a move to another config takes an unanswered toast away', (
    tester,
  ) async {
    final container = await pumpConfigFeedback(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    final connection =
        container.read(connectionStateProvider.notifier) as FakeConnection;
    connection.set(ConnectionStatus.analyzing);
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
    connection.set(ConnectionStatus.connected);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    await feedbackTimesOut(tester);
  });

  testWidgets('an answer about a plan names no plan', (tester) async {
    final analytics = RecordedAnalytics();
    await pumpConfigFeedback(
      tester,
      method: {'label': 'Gold DE', 'isPremium': true, 'enabled': true},
      analytics: analytics,
    );
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    await tester.tap(feedbackLike);
    await tester.pumpAndSettle();
    expect(analytics.events, ['config_feedback liked=true']);
    expect(analytics.methods, ['premium']);
  });

  testWidgets('the core is told of a Like and a Dislike, and of nothing else', (
    tester,
  ) async {
    for (final (icon, good) in [
      (feedbackLike, true),
      (feedbackDislike, false),
    ]) {
      final rating = RecordedRating();
      await pumpConfigFeedback(tester, rating: rating);
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(rating.ratings, isEmpty);
      await tester.tap(icon);
      await tester.pumpAndSettle();
      expect(rating.ratings, [good]);
      await tester.pumpWidget(const SizedBox.shrink());
    }

    final unanswered = RecordedRating();
    await pumpConfigFeedback(tester, rating: unanswered);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    await feedbackTimesOut(tester);
    expect(unanswered.ratings, isEmpty);
  });

  testWidgets('a disconnect takes an unanswered toast away', (tester) async {
    final container = await pumpConfigFeedback(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    (container.read(connectionStateProvider.notifier) as FakeConnection).set(
      ConnectionStatus.disconnected,
    );
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });

  // The main screen goes (another page, a new language) while it asks: the
  // toast goes too, without rebuilding the toast list as the tree is locked.
  testWidgets('leaving the main screen takes the toast away', (tester) async {
    final hostShown = ValueNotifier(true);
    await pumpConfigFeedback(tester, hostShown: hostShown);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    hostShown.value = false;
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });

  testWidgets('the question goes by itself after 5 s', (tester) async {
    await pumpConfigFeedback(tester);
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });

  // A page pushed over the main screen, like Premium, keeps it built.
  testWidgets('no question under a page over the main screen', (tester) async {
    await pumpConfigFeedback(tester);
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            PageRouteBuilder<void>(
              transitionDuration: Duration.zero,
              pageBuilder: (_, _, _) => const Scaffold(body: Text('Premium')),
            ),
          ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
    expect(find.text('Premium'), findsOneWidget);
    expect(find.text(_en.configFeedbackQuestion), findsNothing);
  });
}
