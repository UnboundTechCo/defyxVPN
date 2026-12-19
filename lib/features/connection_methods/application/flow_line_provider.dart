import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlowLineState {
  final int step;
  final int totalSteps;
  final String mode;

  const FlowLineState({this.step = 0, this.totalSteps = 0, this.mode = ''});

  FlowLineState copyWith({int? step, int? totalSteps, String? mode}) {
    return FlowLineState(
      step: step ?? this.step,
      totalSteps: totalSteps ?? this.totalSteps,
      mode: mode ?? this.mode,
    );
  }
}

final flowLineProvider = NotifierProvider<FlowLineNotifier, FlowLineState>(
  FlowLineNotifier.new,
);

class FlowLineNotifier extends Notifier<FlowLineState> {
  static const String _flowLineStepKey = 'flow_line_step';

  /// Where [FlowLineState.mode] is saved. It's loaded asynchronously, so code
  /// that runs at startup reads it from SharedPreferences.
  static const String modeKey = 'flow_line_mode';

  /// The mode while the methods come from an imported flowline file.
  static const String importedMode = 'offline';

  @override
  FlowLineState build() {
    // Sets the state once the saved values are read, after build returns.
    _loadSavedData();
    return const FlowLineState();
  }

  Future<void> _loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStep = prefs.getInt(_flowLineStepKey);
      final savedMode = prefs.getString(modeKey);

      state = FlowLineState(step: savedStep ?? 0, mode: savedMode ?? '');
    } catch (e) {
      AppLog.error('Error loading saved flow line data: $e');
    }
  }

  Future<void> _saveStep() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_flowLineStepKey, state.step);
    } catch (e) {
      AppLog.error('Error saving flow line step: $e');
    }
  }

  void setStep(int step) {
    state = state.copyWith(step: step);
    _saveStep();
  }

  void setTotalSteps(int totalSteps) {
    state = state.copyWith(totalSteps: totalSteps);
    _saveStep();
  }

  void incrementStep() {
    state = state.copyWith(step: state.step + 1);
    _saveStep();
  }

  void resetStep() {
    state = const FlowLineState(step: 0);
    _saveStep();
  }

  Future<void> setMode(String mode) async {
    state = state.copyWith(mode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(modeKey, mode);
  }
}
