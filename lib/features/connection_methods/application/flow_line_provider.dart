import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FlowLineState {
  final int step;
  final int totalSteps;

  const FlowLineState({this.step = 0, this.totalSteps = 0});

  FlowLineState copyWith({int? step, int? totalSteps}) {
    return FlowLineState(
      step: step ?? this.step,
      totalSteps: totalSteps ?? this.totalSteps,
    );
  }
}

final flowLineProvider = NotifierProvider<FlowLineNotifier, FlowLineState>(
  FlowLineNotifier.new,
);

class FlowLineNotifier extends Notifier<FlowLineState> {
  static const String _flowLineStepKey = 'flow_line_step';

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

      state = FlowLineState(step: savedStep ?? 0);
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
}
