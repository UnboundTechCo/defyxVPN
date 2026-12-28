import 'package:flutter/painting.dart';

/// The text size and line height a text story uses.
typedef StoryTextFit = ({double size, double height});

/// Line height for [size]: 1.05 from 50 up (a slogan, Figma Story#3), 1.3
/// from 30 down (a tip, #4, and a report, #5), in between on a straight line.
double storyLineHeightFor(double size) {
  if (size >= 50) return 1.05;
  if (size <= 30) return 1.3;
  return 1.3 - (size - 30) / 20 * 0.25;
}

/// The size [text] is meant to have, in design points, by how long it is:
/// a short slogan 50 (Figma Story#3), a tip of a sentence or two 30 (#4), a
/// report of three paragraphs 20 (#5). Between those lengths the size eases
/// on straight lines, so two tips of nearly the same length look alike.
/// Letters are counted without spaces, so line breaks and spacing don't
/// change it.
double storyTextSizeFor(String text) {
  final letters = text.replaceAll(RegExp(r'\s+'), '').runes.length;
  return _ease(letters, const [(30, 50), (90, 30), (240, 22), (440, 20)]);
}

/// [x] on the line through [points], level before the first and after the
/// last.
double _ease(int x, List<(int, double)> points) {
  if (x <= points.first.$1) return points.first.$2;
  for (var i = 1; i < points.length; i++) {
    final (x1, y1) = points[i];
    if (x <= x1) {
      final (x0, y0) = points[i - 1];
      return y0 + (y1 - y0) * (x - x0) / (x1 - x0);
    }
  }
  return points.last.$2;
}

/// The biggest size, between [min] and [max], at which [text] fits [box]
/// in [style] without breaking a word, with its line height.
///
/// Tips come translated, so the same story is longer in one language than
/// in another: the size is worked out for the text shown, never set by
/// hand. Below [min] the caller has to shrink the text as a whole.
StoryTextFit fitStoryText(
  String text, {
  required TextStyle style,
  required Size box,
  required TextDirection direction,
  required double min,
  required double max,
}) {
  final longestWord = _longestWord(text, style, direction);
  bool fits(double size) {
    final sized = style.copyWith(
      fontSize: size,
      height: storyLineHeightFor(size),
    );
    if (_size(longestWord, sized, direction).width > box.width) return false;
    return _size(text, sized, direction, box.width).height <= box.height;
  }

  if (fits(max)) return (size: max, height: storyLineHeightFor(max));
  var low = min;
  var high = max;
  // Half a point is finer than the eye can tell.
  while (high - low > 0.5) {
    final middle = (low + high) / 2;
    if (fits(middle)) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return (size: low, height: storyLineHeightFor(low));
}

/// The word that is widest in [style]: no size may break it.
String _longestWord(String text, TextStyle style, TextDirection direction) {
  var longest = '';
  var widest = 0.0;
  for (final word in text.split(RegExp(r'\s+'))) {
    if (word.isEmpty) continue;
    final width = _size(word, style, direction).width;
    if (width > widest) {
      widest = width;
      longest = word;
    }
  }
  return longest;
}

Size _size(
  String text,
  TextStyle style,
  TextDirection direction, [
  double maxWidth = double.infinity,
]) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: TextScaler.noScaling,
  )..layout(maxWidth: maxWidth);
  final size = painter.size;
  painter.dispose();
  return size;
}
