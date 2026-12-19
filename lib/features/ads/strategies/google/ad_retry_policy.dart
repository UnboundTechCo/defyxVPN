import 'dart:async';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/domain/ad_load_result.dart';
import 'package:flutter/foundation.dart';

// A failed load is tried again while the tunnel stays down: after 20s,
// then 60s. Only for errors that can pass (internal, network, no fill,
// mediation no fill); an invalid request would fail the same way.
const adMobRetryDelays = [Duration(seconds: 20), Duration(seconds: 60)];
const _retryableErrorCodes = {'0', '2', '3', '9'};

/// Whether a failed load is worth trying again.
///
/// Not the internal error "Retrieve required value in native ad response
/// failed": the SDK fails to fetch one of Google's own assets for this
/// device (the AdChoices icon, missing for some screen densities), so
/// every retry fails the same way and only adds a request.
bool isRetryableAdLoad(AdLoadResult result) {
  if (!_retryableErrorCodes.contains(result.errorCode)) return false;
  final message = (result.errorMessage ?? '').toLowerCase();
  if (result.errorCode == '0' && message.contains('retrieve required value')) {
    return false;
  }
  return true;
}

/// The retries of failed AdMob loads, one timer at a time.
class AdMobRetry {
  Timer? _timer;
  int _attempt = 0;

  void cancel() => _timer?.cancel();

  /// Cancels a pending retry and starts the count over.
  void reset() {
    _timer?.cancel();
    _attempt = 0;
  }

  /// A load succeeded: the next failure starts the count over.
  void succeeded() => _attempt = 0;

  /// Runs [retry] after the next delay, if [result] is worth retrying and
  /// retries are left.
  void schedule(AdLoadResult result, VoidCallback retry) {
    if (!isRetryableAdLoad(result)) {
      AppLog.error(
        'AdMob load failed (${result.errorCode}: ${result.errorMessage}) - '
        'not retried',
      );
      return;
    }
    if (_attempt >= adMobRetryDelays.length) {
      AppLog.error('AdMob load failed (${result.errorCode}) - no retries left');
      return;
    }
    final delay = adMobRetryDelays[_attempt++];
    AppLog.error(
      'AdMob load failed (${result.errorCode}: ${result.errorMessage}) - '
      'retrying in ${delay.inSeconds}s',
    );
    _timer = Timer(delay, retry);
  }
}
