import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// What a screen reader (VoiceOver, TalkBack) finds on the screen, in the
/// order it reads it: one line an element, its words and then what it is.
List<String> readScreen(WidgetTester tester) => [
  for (final node in _spokenNodes(tester)) _spoken(node),
];

/// The controls on the screen that a screen reader can press but not name:
/// it only says "button". Where each is, to find it.
List<String> namelessControls(WidgetTester tester) => [
  for (final node in _spokenNodes(tester))
    if (_words(node).isEmpty && (_canPress(node) || _menu(node).isNotEmpty))
      '${_spoken(node)} at ${_place(node)}',
];

/// What a screen reader calls a button but can't press.
List<String> deadButtons(WidgetTester tester) => [
  for (final node in _spokenNodes(tester))
    if (node.getSemanticsData().flagsCollection case final flags
        when flags.isButton &&
            flags.isEnabled != Tristate.isFalse &&
            !_canPress(node))
      '${_spoken(node)} at ${_place(node)}',
];

/// Buttons that are read as one with the heading beside them. A
/// `Semantics(container: true)` around the button keeps them apart.
List<String> blurredButtons(WidgetTester tester) => [
  for (final node in _spokenNodes(tester))
    if (node.getSemanticsData().flagsCollection case final flags
        when flags.isButton && flags.isHeader)
      '${_spoken(node)} at ${_place(node)}',
];

/// Does what [action] in the screen reader's menu for the element that
/// starts with [name] does.
void chooseAction(WidgetTester tester, String name, String action) {
  final node = _spokenNodes(tester).firstWhere(
    (node) => _words(node).startsWith(name) && _menu(node).contains(action),
  );
  final id = CustomSemanticsAction.getIdentifier(
    CustomSemanticsAction(label: action),
  );
  node.owner!.performAction(node.id, SemanticsAction.customAction, id);
}

/// Presses the element that starts with [name], as a double tap does.
void press(WidgetTester tester, String name) {
  final node = _spokenNodes(
    tester,
  ).firstWhere((node) => _words(node).startsWith(name));
  node.owner!.performAction(node.id, SemanticsAction.tap);
}

Iterable<SemanticsNode> _spokenNodes(WidgetTester tester) sync* {
  final root = tester
      .binding
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  yield* _walk(root);
}

Iterable<SemanticsNode> _walk(SemanticsNode node) sync* {
  final data = node.getSemanticsData();
  if (data.flagsCollection.isHidden) return;
  if (_words(node).isNotEmpty || _canPress(node) || _menu(node).isNotEmpty) {
    yield node;
  }
  if (node.mergeAllDescendantsIntoThisNode) return;
  for (final child in node.debugListChildrenInOrder(
    DebugSemanticsDumpOrder.traversalOrder,
  )) {
    yield* _walk(child);
  }
}

bool _canPress(SemanticsNode node) =>
    node.getSemanticsData().hasAction(SemanticsAction.tap);

/// The actions in a screen reader's menu for [node], such as "Move up".
List<String> _menu(SemanticsNode node) => [
  for (final id in node.getSemanticsData().customSemanticsActionIds ?? <int>[])
    ?CustomSemanticsAction.getAction(id)?.label,
];

String _words(SemanticsNode node) {
  final data = node.getSemanticsData();
  return [
    data.label,
    data.value,
    data.hint,
    data.tooltip,
  ].where((text) => text.trim().isNotEmpty).join(' | ').replaceAll('\n', ', ');
}

String _spoken(SemanticsNode node) {
  final flags = node.getSemanticsData().flagsCollection;
  final kinds = [
    if (flags.isButton) 'button',
    if (flags.isTextField) 'text field',
    if (flags.isHeader) 'heading',
    if (flags.isLink) 'link',
    if (flags.isImage) 'image',
    if (flags.isLiveRegion) 'live',
    if (flags.isToggled == Tristate.isTrue) 'on',
    if (flags.isToggled == Tristate.isFalse) 'off',
    if (flags.isChecked == CheckedState.isTrue) 'checked',
    if (flags.isChecked == CheckedState.isFalse) 'not checked',
    if (flags.isSelected == Tristate.isTrue) 'selected',
    if (flags.isExpanded == Tristate.isTrue) 'open',
    if (flags.isExpanded == Tristate.isFalse) 'closed',
    if (flags.isEnabled == Tristate.isFalse) 'disabled',
    if (_canPress(node)) 'press',
    ..._menu(node),
  ];
  return '${_words(node)} [${kinds.join(', ')}]';
}

String _place(SemanticsNode node) {
  var rect = node.rect;
  for (SemanticsNode? up = node; up != null; up = up.parent) {
    if (up.transform != null) {
      rect = MatrixUtils.transformRect(up.transform!, rect);
    }
  }
  return '${rect.left.round()},${rect.top.round()} '
      '${rect.width.round()}x${rect.height.round()}';
}
