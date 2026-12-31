import 'package:flutter/widgets.dart';

/// Tells D-pad traversal about a header pinned over the top of the scrolling
/// page in [child].
///
/// Rows scroll behind such a header, where they count as off-screen, and its
/// controls would otherwise be nearer to the first visible row than the row
/// above it.
class PinnedHeaderScope extends InheritedWidget {
  const PinnedHeaderScope({
    super.key,
    required this.headerNode,
    required super.child,
  });

  /// The node of the [Focus] around the header. It isn't focusable itself.
  final FocusNode headerNode;

  /// The header over the page [node] is in, unless [node] is part of it.
  static FocusNode? headerOver(FocusNode node) {
    final header = node.context
        ?.getInheritedWidgetOfExactType<PinnedHeaderScope>()
        ?.headerNode;
    if (header?.context == null || node.ancestors.contains(header)) return null;
    return header;
  }

  @override
  bool updateShouldNotify(PinnedHeaderScope oldWidget) =>
      headerNode != oldWidget.headerNode;
}
