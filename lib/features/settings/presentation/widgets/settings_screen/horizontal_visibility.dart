/// Where a card sits in a horizontal scroll view, in content coordinates.
/// [left] is the card's left edge on screen; [scrollOffset] and
/// [viewportWidth] describe the scroll view.
class HorizontalVisibility {
  const HorizontalVisibility({
    required this.left,
    required this.width,
    required this.scrollOffset,
    required this.viewportWidth,
  });

  final double left;
  final double width;
  final double scrollOffset;
  final double viewportWidth;

  double get _centerInContent => left + scrollOffset + (width / 2);

  /// Whether the card's centre is in view (lenient: half a card is enough).
  bool get isCenterVisible =>
      _centerInContent >= scrollOffset &&
      _centerInContent <= scrollOffset + viewportWidth;

  /// The scroll offset that centres the card, before clamping.
  double get centeringOffset => _centerInContent - (viewportWidth / 2);
}
