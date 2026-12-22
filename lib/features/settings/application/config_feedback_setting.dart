import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _configFeedbackKey = 'config_feedback_enabled';

/// Whether the app asks for feedback on the configuration after a connect
/// (Diagnostics & Experiments). On by default.
class ConfigFeedbackSetting extends Notifier<bool> {
  bool _changed = false;

  @override
  bool build() {
    unawaited(_load());
    return true;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getBool(
        _configFeedbackKey,
      );
      if (saved != null && !_changed) state = saved;
    } catch (_) {
      // No stored choice can be read: keep the default.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _changed = true;
    state = enabled;
    try {
      await (await SharedPreferences.getInstance()).setBool(
        _configFeedbackKey,
        enabled,
      );
    } catch (_) {
      // Kept for this run only.
    }
  }
}

final configFeedbackSettingProvider =
    NotifierProvider<ConfigFeedbackSetting, bool>(ConfigFeedbackSetting.new);
