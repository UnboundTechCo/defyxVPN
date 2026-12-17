import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether the Defyx Assistant's chat is open over the home screen. The
/// sparkle button and the quick menu's Support open it; Back, a tap beside
/// it or leaving the home screen close it.
final assistantOpenProvider = StateProvider<bool>((ref) => false);

/// Whether this install has ever opened the chat. Until it has, the home
/// screen asks "Do you need any help?" once a run.
abstract final class AssistantSeen {
  static const key = 'assistant_seen';

  static Future<bool> get() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(key) ?? false;
    } catch (e) {
      AppLog.error('Failed to read whether the assistant was opened: $e');
      return true;
    }
  }

  static Future<void> mark() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, true);
    } catch (e) {
      AppLog.error('Failed to store that the assistant was opened: $e');
    }
  }
}
