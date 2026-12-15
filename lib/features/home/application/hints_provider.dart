import 'dart:convert';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/home/data/models/hint.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage.dart';
import 'package:defyx_vpn/core/storage/secure_storage/secure_storage_const.dart';
import 'package:defyx_vpn/core/l10n/language_provider.dart';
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

/// The link a tip may open, or null when it has none the app will open.
///
/// Only absolute https links with a host and no user name: tips come from
/// api.json, and a link must never start another app through its own
/// scheme (intent:, tg:, file:, …) or hide its real host
/// (`https://t.me@example.com`).
String? safeTipLink(String? url) {
  final trimmed = url?.trim() ?? '';
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  return trimmed;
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

    // If no hints or empty list, use defaults
    if (allHints.isEmpty) {
      return _defaultHints;
    }
    // Apply translations based on current locale
    final localizedHints = allHints
        .map((hint) => _applyTranslation(hint, currentLocale))
        .toList();

    return localizedHints;
  } catch (e) {
    // On any error, return default hints
    AppLog.error('Error loading hints: $e');
    return _defaultHints;
  }
});
