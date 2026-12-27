import 'package:flutter/foundation.dart';

/// The app builds a tip is for, from its api.json `audience` key:
///
/// ```json
/// "audience": {"platforms": ["android"], "min_build": 390, "max_build": 400}
/// ```
///
/// Every key is optional; no `platforms` means all of them. A tip with an
/// audience is checked against it instead of its `platform:` tags: those
/// then only tell apps that don't know audiences whether to show it. Bad
/// values are left out, so one never drops the whole tip list.
class HintAudience {
  const HintAudience({this.platforms = const {}, this.minBuild, this.maxBuild});

  final Set<String> platforms;
  final int? minBuild;
  final int? maxBuild;

  static HintAudience? fromJson(Object? json) {
    if (json is! Map) return null;
    final platforms = json['platforms'];
    return HintAudience(
      platforms: platforms is List
          ? platforms.whereType<String>().toSet()
          : const {},
      minBuild: _build(json['min_build']),
      maxBuild: _build(json['max_build']),
    );
  }

  /// Whether the app at [build] on [platform] is meant. A build that isn't
  /// known fits no build limit.
  bool includes({required String platform, required int? build}) {
    if (platforms.isNotEmpty && !platforms.contains(platform)) return false;
    if (minBuild == null && maxBuild == null) return true;
    return build != null &&
        (minBuild == null || build >= minBuild!) &&
        (maxBuild == null || build <= maxBuild!);
  }

  Map<String, dynamic> toJson() => {
    if (platforms.isNotEmpty) 'platforms': platforms.toList(),
    if (minBuild != null) 'min_build': minBuild,
    if (maxBuild != null) 'max_build': maxBuild,
  };

  @override
  bool operator ==(Object other) =>
      other is HintAudience &&
      setEquals(other.platforms, platforms) &&
      other.minBuild == minBuild &&
      other.maxBuild == maxBuild;

  @override
  int get hashCode =>
      Object.hash(Object.hashAllUnordered(platforms), minBuild, maxBuild);

  @override
  String toString() => 'HintAudience(${toJson()})';

  static int? _build(Object? value) => value is int ? value : null;
}

HintAudience? hintAudienceFromJson(Object? json) => HintAudience.fromJson(json);

Object? hintAudienceToJson(HintAudience? audience) => audience?.toJson();

/// A tip's `until`: an ISO 8601 time, or null when it has none or a bad one.
DateTime? hintUntilFromJson(Object? json) =>
    json is String ? DateTime.tryParse(json) : null;

/// A tip's `emergency`: only a real `true` counts.
bool hintEmergencyFromJson(Object? json) => json == true;
