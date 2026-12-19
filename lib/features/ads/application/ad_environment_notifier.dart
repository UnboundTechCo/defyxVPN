import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/ads/application/advertise_director.dart';
import 'package:defyx_vpn/features/ads/domain/ad_environment.dart';
import 'package:defyx_vpn/features/connection_methods/application/flowline_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Works out [AdEnvironment] and works it out again whenever new flowline
/// settings are saved, so a change to `disabledAdmob` on the server takes
/// effect as soon as the app downloads it.
///
/// Stays loading (no ads at all) until the settings exist: on a fresh install
/// they arrive moments later, when the splash screen saves the flowline. It
/// only emits when the decision changes, so dependants such as
/// `adStrategyManagerProvider` are not rebuilt on every save.
class AdEnvironmentNotifier extends Notifier<AsyncValue<AdEnvironment>> {
  /// Tests pass [isAdMobDisabled] and [isMobile]; the app reads them from
  /// the flowline settings and the platform.
  AdEnvironmentNotifier({
    Future<bool?> Function()? isAdMobDisabled,
    bool? isMobile,
  }) : _isAdMobDisabledOverride = isAdMobDisabled,
       _isMobile = isMobile ?? (Platform.isAndroid || Platform.isIOS);

  final Future<bool?> Function()? _isAdMobDisabledOverride;
  final bool _isMobile;
  bool _refreshing = false;
  bool _refreshAgain = false;
  bool _disposed = false;

  /// [AdvertiseDirector.isAdMobDisabled] in the app: null while unknown.
  Future<bool?> _isAdMobDisabled() =>
      _isAdMobDisabledOverride?.call() ??
      AdvertiseDirector.isAdMobDisabled(ref);

  @override
  AsyncValue<AdEnvironment> build() {
    ref.listen(flowlineSettingsRevisionProvider, (_, _) => refresh());
    ref.onDispose(() => _disposed = true);
    refresh();
    return const AsyncValue.loading();
  }

  Future<void> refresh() async {
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    try {
      do {
        _refreshAgain = false;
        final adMobDisabled = await _isAdMobDisabled();
        if (_disposed) return;
        if (adMobDisabled == null) {
          AppLog.debug('Ad environment: waiting for flowline settings');
          continue;
        }

        final environment = AdEnvironment(
          adMobIsDisabled: adMobDisabled,
          isMobilePlatform: _isMobile,
          shouldInitializeAdMob: _isMobile && !adMobDisabled,
        );
        if (state.valueOrNull != environment) {
          AppLog.debug('Ad environment: $environment');
          state = AsyncValue.data(environment);
        }
      } while (_refreshAgain && !_disposed);
    } catch (e) {
      // Keep the last decision; the next settings save tries again.
      AppLog.error('Ad environment: could not be worked out: $e');
    } finally {
      _refreshing = false;
    }
  }
}

/// Provider for ad environment configuration
///
/// Business rules:
/// - Time zones listed in the server's `disabledAdmob` (or "general"):
///   don't initialize AdMob, only use internal ads
/// - Desktop platforms: don't initialize AdMob, only use internal ads
/// - Everyone else on mobile: initialize AdMob, use both strategies
final adEnvironmentProvider =
    NotifierProvider<AdEnvironmentNotifier, AsyncValue<AdEnvironment>>(
      AdEnvironmentNotifier.new,
    );
