import 'package:flutter/foundation.dart';

/// Ad Environment Configuration
///
/// Whether this device runs AdMob, as decided by `AdvertiseDirector.isAdMobDisabled`.
@immutable
class AdEnvironment {
  final bool adMobIsDisabled;
  final bool isMobilePlatform;
  final bool shouldInitializeAdMob;

  const AdEnvironment({
    required this.adMobIsDisabled,
    required this.isMobilePlatform,
    required this.shouldInitializeAdMob,
  });

  @override
  bool operator ==(Object other) =>
      other is AdEnvironment &&
      other.adMobIsDisabled == adMobIsDisabled &&
      other.isMobilePlatform == isMobilePlatform &&
      other.shouldInitializeAdMob == shouldInitializeAdMob;

  @override
  int get hashCode =>
      Object.hash(adMobIsDisabled, isMobilePlatform, shouldInitializeAdMob);

  @override
  String toString() =>
      'AdEnvironment(adMobDisabled: $adMobIsDisabled, isMobile: $isMobilePlatform, initAdMob: $shouldInitializeAdMob)';
}
