import 'package:version/version.dart';

const updateReminderInterval = Duration(days: 3);

typedef UpdateCheck = ({UpdatePrompt prompt, List<dynamic>? changeLog});

enum UpdatePrompt { none, available, recommended, required }

/// Parses an app version string such as "5.13.3" or "5.13.3+316", ignoring
/// the "+build" part the same way the update check does. Returns null when
/// the string is missing or can't be parsed.
Version? parseAppVersion(Object? raw) {
  if (raw is! String || raw.isEmpty) return null;
  try {
    return Version.parse(raw.split('+').first);
  } catch (_) {
    return null;
  }
}

/// The highest version that flowline's `forceUpdate` map marks as forced and
/// that this store already offers, i.e. no higher than [latestVersion].
///
/// A forced release stays the minimum version after newer, unforced releases
/// come out: anyone still below it has to update. Forced versions above
/// [latestVersion] are skipped because this store doesn't have them yet (the
/// map is shared by every store).
String? minimumForcedVersion(Map? forceUpdate, Object? latestVersion) {
  final latest = parseAppVersion(latestVersion);
  if (forceUpdate == null || latest == null) return null;

  String? minimumKey;
  Version? minimum;
  for (final entry in forceUpdate.entries) {
    if (entry.value != true) continue;
    final forced = parseAppVersion(entry.key);
    if (forced == null || forced > latest) continue;
    if (minimum == null || forced > minimum) {
      minimum = forced;
      minimumKey = entry.key as String;
    }
  }
  return minimumKey;
}

Object? forStore(Object? perStore, String buildType) {
  if (perStore is! Map) return null;
  return perStore[buildType == 'appStore' ? 'appleStore' : buildType];
}

String? recommendedVersionFor(
  Object? recommendedVersion,
  Object? latestVersion,
) {
  final recommended = parseAppVersion(recommendedVersion);
  final latest = parseAppVersion(latestVersion);
  if (recommended == null || latest == null) return null;
  return (recommended > latest ? latest : recommended).toString();
}

UpdatePrompt updatePromptFor({
  Version? installed,
  Version? minimum,
  Version? recommended,
  Version? latest,
}) {
  if (installed == null) return UpdatePrompt.none;
  if (minimum != null && installed < minimum) return UpdatePrompt.required;
  if (recommended != null && installed < recommended) {
    return UpdatePrompt.recommended;
  }
  if (latest != null && installed < latest) return UpdatePrompt.available;
  return UpdatePrompt.none;
}

bool isUpdateReminderDue(DateTime? lastShown, DateTime now) =>
    lastShown == null || now.difference(lastShown) >= updateReminderInterval;
