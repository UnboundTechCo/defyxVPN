import 'package:defyx_vpn/features/support/domain/assistant_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the chat may use, set in Settings › Diagnostics & Experiments and
/// kept on the device.
final assistantPreferencesProvider =
    NotifierProvider<AssistantPreferencesNotifier, AssistantPreferences>(
      AssistantPreferencesNotifier.new,
    );

class AssistantPreferencesNotifier extends Notifier<AssistantPreferences> {
  static const _shareKey = 'assistant_share_details';
  static const _trainingKey = 'assistant_training';

  @override
  AssistantPreferences build() {
    _load();
    return const AssistantPreferences();
  }

  Future<void> setShareDetails(bool value) async {
    state = state.copyWith(shareDetails: value);
    await _save(_shareKey, value);
  }

  Future<void> setTraining(bool value) async {
    state = state.copyWith(training: value);
    await _save(_trainingKey, value);
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      state = AssistantPreferences(
        shareDetails: prefs.getBool(_shareKey) ?? true,
        training: prefs.getBool(_trainingKey) ?? true,
      );
    } catch (_) {
      // Unreadable: the defaults stand.
    }
  }

  Future<void> _save(String key, bool value) async {
    try {
      await (await SharedPreferences.getInstance()).setBool(key, value);
    } catch (_) {
      // Not kept for the next run; this one still uses it.
    }
  }
}
