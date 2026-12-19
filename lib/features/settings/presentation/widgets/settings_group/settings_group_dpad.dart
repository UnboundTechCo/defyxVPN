import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// D-pad state of a settings group: which row has focus and which one is
/// being moved. Rows of a reorderable list are rebuilt when they move, so the
/// group owns their focus nodes to keep focus on a moving row. Keys are item
/// ids, or the layout keys of section and plan headers.
class SettingsGroupDpad extends ChangeNotifier {
  SettingsGroupDpad({required bool Function() haptics}) : _haptics = haptics {
    FocusManager.instance.addHighlightModeListener(_handleHighlightModeChange);
  }

  /// Whether haptic feedback is on.
  final bool Function() _haptics;

  final Map<String, FocusNode> _focusNodes = {};
  FocusHighlightMode _highlightMode = FocusManager.instance.highlightMode;
  String? _focusedKey;
  String? _movingKey;
  bool _moveInFlight = false;
  bool _disposed = false;

  FocusHighlightMode get highlightMode => _highlightMode;
  String? get focusedKey => _focusedKey;
  String? get movingKey => _movingKey;

  void _handleHighlightModeChange(FocusHighlightMode mode) {
    if (_disposed || mode == _highlightMode) return;
    _highlightMode = mode;
    notifyListeners();
  }

  FocusNode focusNodeFor(String key) => _focusNodes.putIfAbsent(
    key,
    () => FocusNode(debugLabel: 'SettingsItem($key)'),
  );

  void handleFocusChange(String key, bool hasFocus) {
    if (hasFocus) {
      if (_focusedKey != key) {
        _focusedKey = key;
        notifyListeners();
      }
    } else if (_focusedKey == key) {
      _focusedKey = null;
      // Focus left the row being moved (e.g. a dialog opened).
      if (_movingKey == key) _movingKey = null;
      notifyListeners();
    }
  }

  void startMove(String key) {
    if (_haptics()) {
      HapticFeedback.mediumImpact();
    }
    _movingKey = key;
    notifyListeners();
  }

  void endMove() {
    if (_movingKey == null) return;
    _movingKey = null;
    notifyListeners();
  }

  /// Back ends the move mode; returns whether it did.
  Future<bool> handleBackButton() async {
    if (_movingKey == null) return false;
    endMove();
    return true;
  }

  /// Moves the block [key] one position up (-1) or down (+1) within the list
  /// whose block keys are [keys]; [reorder] makes the move.
  void moveBlock(
    String key,
    int delta,
    List<String> keys,
    void Function(int from, int to)? reorder,
  ) {
    // One move per frame: the index math needs the list rebuilt from the
    // previous move first (holding Up/Down repeats the key quickly).
    if (_moveInFlight) return;
    final from = keys.indexOf(key);
    final to = from + delta;
    if (from < 0 || to < 0 || to >= keys.length) return;

    if (_haptics()) {
      HapticFeedback.selectionClick();
    }
    _moveInFlight = true;
    reorder?.call(from, to);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _moveInFlight = false;
      final node = _focusNodes[key];
      if (_disposed || node == null) return;
      node.requestFocus();
      final rowContext = node.context;
      if (rowContext != null && rowContext.mounted) {
        Scrollable.ensureVisible(
          rowContext,
          alignment: 0.5,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  /// The move hint under the focused row, when the D-pad is in use and the
  /// row can move.
  String? hint(
    String key,
    AppLocalizations l10n, {
    required bool canMove,
    required bool canReorder,
  }) {
    if (_highlightMode != FocusHighlightMode.traditional ||
        _focusedKey != key ||
        !canMove ||
        !canReorder) {
      return null;
    }
    return _movingKey == key ? l10n.tvMoveModeHint : l10n.tvHoldOkToReorder;
  }

  @override
  void dispose() {
    _disposed = true;
    FocusManager.instance.removeHighlightModeListener(
      _handleHighlightModeChange,
    );
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }
}
