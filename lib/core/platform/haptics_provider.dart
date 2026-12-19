import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _hapticsEnabledKey = 'haptics_enabled';

class HapticsNotifier extends Notifier<bool> {
  final SharedPreferences _prefs;

  HapticsNotifier(this._prefs);

  @override
  bool build() => _prefs.getBool(_hapticsEnabledKey) ?? true;

  Future<void> setEnabled(bool enabled) async {
    await _prefs.setBool(_hapticsEnabledKey, enabled);
    state = enabled;
  }
}

final hapticsProvider = NotifierProvider<HapticsNotifier, bool>(() {
  throw UnimplementedError('hapticsProvider must be overridden');
});
