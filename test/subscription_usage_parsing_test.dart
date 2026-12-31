import 'package:defyx_vpn/features/premium/domain/subscription_usage_dto.dart';
import 'package:defyx_vpn/features/premium/application/marketplace_info_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/marketplace_fakes.dart';

const _label = marketplaceLabel;
const _link = marketplaceLink;
const _flowLine = marketplaceFlowLine;
const _usageJson = marketplaceUsageJson;

void main() {
  group('SubscriptionLinkResolver', () {
    test('returns the subscription link of the matching premium method', () {
      expect(
        SubscriptionLinkResolver.fromFlowLine(_flowLine(_link), _label),
        _link,
      );
    });

    test('returns null when the method has no subscription link', () {
      expect(
        SubscriptionLinkResolver.fromFlowLine(
          _flowLine(_link),
          'Premium 1M SOS',
        ),
        isNull,
      );
    });

    test('returns null for unknown labels and broken flowlines', () {
      expect(
        SubscriptionLinkResolver.fromFlowLine(_flowLine(_link), 'Unknown'),
        isNull,
      );
      expect(
        SubscriptionLinkResolver.fromFlowLine(_flowLine(_link), 'WARP'),
        isNull,
      );
      expect(SubscriptionLinkResolver.fromFlowLine(null, _label), isNull);
      expect(SubscriptionLinkResolver.fromFlowLine('', _label), isNull);
      expect(SubscriptionLinkResolver.fromFlowLine('{"a":1}', _label), isNull);
      expect(SubscriptionLinkResolver.fromFlowLine('not json', _label), isNull);
    });
  });

  group('SubscriptionUsageResponse', () {
    test('parses the response and computes the used fractions', () {
      final usage = SubscriptionUsageResponse.fromJson(_usageJson);

      expect(usage.remainingVolumeGb, 99);
      expect(usage.totalVolumeGb, 300);
      expect(usage.remainingDays, 3);
      expect(usage.totalDays, 60);
      expect(usage.expireAt, DateTime.utc(2026, 11, 27, 18, 2, 55, 918));
      expect(usage.devices, isNull);
      expect(usage.usedVolumeFraction, closeTo(0.67, 0.001));
      expect(usage.usedDaysFraction, closeTo(0.95, 0.001));
    });

    test('reads whether a jump finds a server, and leaves it open', () {
      bool? canJump(Map<String, Object> answer) =>
          SubscriptionUsageResponse.fromJson({
            ..._usageJson,
            ...answer,
          }).canJump;

      expect(canJump({'can_jump': true}), isTrue);
      expect(canJump({'can_jump': false}), isFalse);
      expect(canJump({}), isNull);
    });

    test('keeps the fractions inside 0..1 for empty or overused plans', () {
      final empty = SubscriptionUsageResponse.fromJson({
        ..._usageJson,
        'total_volume_gb': 0,
        'total_days': 0,
      });
      final overused = SubscriptionUsageResponse.fromJson({
        ..._usageJson,
        'remaining_volume_gb': -5.5,
        'remaining_days': -2,
      });

      expect(empty.usedVolumeFraction, 0);
      expect(empty.usedDaysFraction, 0);
      expect(overused.usedVolumeFraction, 1);
      expect(overused.usedDaysFraction, 1);
    });

    test('shows an overused volume as nothing left, never negative', () {
      final overused = SubscriptionUsageResponse.fromJson({
        ..._usageJson,
        'remaining_volume_gb': -9401.4,
      });

      expect(overused.remainingVolumeGb, 0);
      expect(overused.usedVolumeFraction, 1);
    });
  });
}
