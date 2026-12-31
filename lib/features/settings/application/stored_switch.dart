import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A switch of the settings, kept on the device. It has its default while the
/// stored choice is being read, and when there is none.
abstract class StoredSwitch extends Notifier<bool> {
  StoredSwitch(this._key, {required bool byDefault}) : _byDefault = byDefault;

  final String _key;
  final bool _byDefault;
  late Future<void> _read;
  bool _changed = false;

  @override
  bool build() {
    _read = _load();
    return _byDefault;
  }

  /// What the user chose, once it is read: for what can't wait for a change.
  Future<bool> chosen() async {
    await _read;
    return state;
  }

  Future<void> _load() async {
    try {
      final saved = (await SharedPreferences.getInstance()).getBool(_key);
      if (saved != null && !_changed) state = saved;
    } catch (_) {
      // No stored choice can be read: keep the default.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _changed = true;
    state = enabled;
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, enabled);
    } catch (_) {
      // Kept for this run only.
    }
  }
}
