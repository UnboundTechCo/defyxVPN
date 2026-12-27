import 'dart:convert';
import 'dart:io';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/platform/app_build.dart';
import 'package:defyx_vpn/features/home/domain/hint.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
import 'package:defyx_vpn/features/home/application/tip_tags.dart';
import 'package:defyx_vpn/features/vpn/application/last_failure_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Default fallback hints
final _defaultHints = [
  const Hint(
    title: 'Hello 👋',
    message:
        'DEFYX can provide you with a safer and more private browsing experience.',
  ),
  const Hint(
    title: null,
    message:
        'It\'s recommended to protect your sensitive information and stay cautious about the websites you visit.',
  ),
];

/// The company's domains a tip's mail link may write to.
const tipMailDomains = {'unboundtech.de', 'defyxvpn.com'};

/// One address, then an optional query: no second address.
final _mailLink = RegExp(
  r'^mailto:[a-z0-9._+-]+@([a-z0-9-]+(?:\.[a-z0-9-]+)+)(?:\?(.*))?$',
  caseSensitive: false,
);

/// The link a tip may open, or null when it has none the app will open.
///
/// Absolute https links with a host and no user name, or mail to one
/// address at [tipMailDomains] with at most a subject and a body: tips come
/// from api.json, and a link must never start another app through its own
/// scheme (intent:, tg:, file:, …), hide its real host
/// (`https://t.me@example.com`) or send mail to anyone else. The Growth
/// Center checks the same (market-backend `tips/tip-link.ts`).
String? safeTipLink(String? url) {
  final trimmed = url?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  if (trimmed.toLowerCase().startsWith('mailto:')) {
    return _safeMailLink(trimmed);
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return trimmed;
}

String? _safeMailLink(String url) {
  final match = _mailLink.firstMatch(url);
  if (match == null) return null;
  if (!tipMailDomains.contains(match.group(1)!.toLowerCase())) return null;
  final query = match.group(2) ?? '';
  if (query.isEmpty) return url;
  try {
    final fields = Uri.splitQueryString(query).keys.map((k) => k.toLowerCase());
    return fields.every((k) => k == 'subject' || k == 'body') ? url : null;
  } on FormatException {
    return null;
  } on ArgumentError {
    // Bad percent-encoding, such as a truncated `%E0`.
    return null;
  }
}

// Helper function to apply translation to a hint based on locale
Hint _applyTranslation(Hint hint, String localeCode) {
  // If no translations or no translation for this locale, return original hint
  if (hint.translate == null || !hint.translate!.containsKey(localeCode)) {
    return hint;
  }

  try {
    final translation = hint.translate![localeCode];
    if (translation is Map<String, dynamic>) {
      final translatedTitle = translation['title'] as String?;
      final translatedDesc = translation['desc'] as String?;

      // Return hint with translated content, fallback to original if translation is missing
      return hint.copyWith(
        title: translatedTitle ?? hint.title,
        message: translatedDesc ?? hint.message,
      );
    }
  } catch (e) {
    AppLog.error('Error applying translation: $e');
  }

  return hint;
}

// Provider that loads ALL hints from flowline API
final selectedHintsProvider = FutureProvider<List<Hint>>((ref) async {
  final secureStorage = ref.watch(secureStorageProvider);
  final languageState = ref.watch(languageProvider);
  final currentLocale = languageState.language.code;
  final lastFailure = ref.watch(lastConnectFailureProvider);
  final appBuild = ref.watch(appBuildProvider.future);
  final tipContext = TipContext(
    platform: Platform.operatingSystem,
    build: await appBuild,
    language: currentLocale,
    lastFailure: lastFailure,
    now: DateTime.now(),
  );

  try {
    // Try to read tips from secure storage
    final hintsJson = await secureStorage.read(apiTipsKey);

    if (hintsJson == null || hintsJson.isEmpty) {
      return _defaultHints;
    }

    // Parse hints from JSON
    final List<dynamic> hintsData = json.decode(hintsJson);

    final List<Hint> allHints = hintsData
        .map((json) => Hint.fromJson(json as Map<String, dynamic>))
        .toList();

    // R2: the tips meant for this phone, `after_failure` ones first just
    // after a failed connection.
    final fitting = chooseTips(allHints, tipContext);

    // If no hints or empty list, use defaults
    if (fitting.isEmpty) {
      return _defaultHints;
    }
    // Apply translations based on current locale
    final localizedHints = fitting
        .map((hint) => _applyTranslation(hint, currentLocale))
        .toList();

    return localizedHints;
  } catch (e) {
    // On any error, return default hints
    AppLog.error('Error loading hints: $e');
    return _defaultHints;
  }
});
