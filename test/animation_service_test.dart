import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:flutter/animation.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnimationService.conditionalRepeat', () {
    test('leaves a zero-duration controller still instead of throwing', () {
      // Made on low battery: adjustDuration gave it Duration.zero.
      final controller = AnimationController(
        vsync: const _TestVSync(),
        duration: Duration.zero,
      );
      addTearDown(controller.dispose);

      expect(
        () => AnimationService().conditionalRepeat(controller, reverse: true),
        returnsNormally,
      );
      expect(controller.isAnimating, isFalse);
    });

    test('repeats a controller that has a duration', () {
      final controller = AnimationController(
        vsync: const _TestVSync(),
        duration: const Duration(milliseconds: 500),
      );
      addTearDown(controller.dispose);

      AnimationService().conditionalRepeat(controller);
      expect(controller.isAnimating, isTrue);
      controller.stop();
    });
  });

  group('AnimationService.repeatDecoration', () {
    AnimationController decoration(WidgetTester tester) {
      final controller = AnimationController(
        vsync: tester,
        duration: const Duration(milliseconds: 650),
      );
      addTearDown(controller.dispose);
      return controller;
    }

    testWidgets('rests where it began after a while on Windows', (
      tester,
    ) async {
      final controller = decoration(tester);
      AnimationService().repeatDecoration(controller);
      await tester.pump();

      await tester.pump(AnimationService.windowsDecorationTime);
      expect(controller.isAnimating, isTrue);

      // As if the app came back to the front long after the end.
      await tester.pump(const Duration(milliseconds: 60300));
      expect(controller.isAnimating, isFalse);
      expect(controller.value, 0);
      expect(tester.binding.hasScheduledFrame, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('moves again when asked, for the full while, on Windows', (
      tester,
    ) async {
      final controller = decoration(tester);
      AnimationService().repeatDecoration(controller);
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));

      AnimationService().repeatDecoration(controller);
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
      expect(controller.isAnimating, isTrue);

      await tester.pump(const Duration(seconds: 5));
      expect(controller.isAnimating, isFalse);
      expect(controller.value, 0);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('goes on endlessly elsewhere, undisturbed when asked again', (
      tester,
    ) async {
      final controller = decoration(tester);
      AnimationService().repeatDecoration(controller);
      await tester.pump();
      await tester.pump(const Duration(minutes: 5, milliseconds: 100));
      expect(controller.isAnimating, isTrue);

      final before = controller.value;
      AnimationService().repeatDecoration(controller);
      await tester.pump();
      expect(controller.value, before);
      controller.stop();
    }, variant: TargetPlatformVariant.all(excluding: {TargetPlatform.windows}));
  });
}

class _TestVSync implements TickerProvider {
  const _TestVSync();

  @override
  Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}
