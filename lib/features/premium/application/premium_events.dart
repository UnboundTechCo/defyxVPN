import 'dart:async';

import 'package:defyx_vpn/core/telemetry/analytics/firebase_analytics_service.dart';
import 'package:defyx_vpn/features/premium/data/dtos/plans_dto.dart';
import 'package:defyx_vpn/features/premium/domain/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final premiumEventsProvider = Provider<PremiumEvents>((ref) => PremiumEvents());

/// The steps to Premium, which show where buyers stop:
/// - `premium_opened`: the Premium page opened;
/// - `premium_plan_chosen`: the user went on with a plan;
/// - `premium_pay_started`: they tapped Pay Now;
/// - `premium_paid` or `premium_pay_failed`: how that ended.
///
/// A plan goes by its months and devices alone: no name, price or account.
/// Sent through FirebaseAnalyticsService, so only with the user's consent.
class PremiumEvents {
  PremiumEvents([FirebaseAnalyticsService? analytics])
    : _analytics = analytics ?? FirebaseAnalyticsService();

  final FirebaseAnalyticsService _analytics;

  void opened({required bool hasPremium}) =>
      _log('premium_opened', {'has_premium': hasPremium ? 'yes' : 'no'});

  void planChosen(PlansResponse plan) =>
      _log('premium_plan_chosen', _about(plan, null));

  void payStarted(PlansResponse plan, int? devices) =>
      _log('premium_pay_started', _about(plan, devices));

  void paid(PlansResponse plan, int? devices) =>
      _log('premium_paid', _about(plan, devices));

  /// Signing in, which paying needs, didn't work.
  void signInFailed(PlansResponse plan, int? devices) =>
      _failed(plan, devices, 'sign_in');

  /// The server refused, e.g. with 403 for a balance that is too low, or
  /// never answered.
  void payFailed(PlansResponse plan, int? devices, Object error) {
    final status = error is ApiException ? error.statusCode : null;
    _failed(plan, devices, status == null ? 'no_answer' : 'status_$status');
  }

  void _failed(PlansResponse plan, int? devices, String reason) {
    final about = _about(plan, devices);
    _log('premium_pay_failed', {...about, 'reason': reason});
  }

  Map<String, String> _about(PlansResponse plan, int? devices) => {
    'months': '${(plan.durationDays / 30).round()}',
    if (devices != null) 'devices': '$devices',
  };

  void _log(String name, Map<String, String> parameters) =>
      unawaited(_analytics.logEvent(name: name, parameters: parameters));
}
