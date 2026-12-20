/// The shortest and longest time a story stays on screen.
const minStoryDuration = Duration(seconds: 6);
const maxStoryDuration = Duration(seconds: 30);

/// Time to notice a story before reading it.
const _settleMs = 4000;

/// About 150 words a minute: tips are instructions read on a phone, mostly
/// in Persian, while a bar runs.
const _msPerWord = 400;

/// Chinese, Japanese and Korean characters, written without spaces.
final _cjk = RegExp(
  r'[\u3040-\u30FF\u3400-\u4DBF\u4E00-\u9FFF\uAC00-\uD7AF\uF900-\uFAFF]',
);

/// How many words [text] reads as. Between spaces a word is a word; CJK
/// text has no spaces, so there every two characters count as one.
int storyReadingWords(String text) {
  final cjk = _cjk.allMatches(text).length;
  final spaced = text
      .replaceAll(_cjk, ' ')
      .split(RegExp(r'\s+'))
      .where((word) => word.contains(RegExp(r'[\p{L}\p{N}]', unicode: true)))
      .length;
  return spaced + (cjk + 1) ~/ 2;
}

/// How long [text] stays: time to notice it plus reading time, between
/// [minStoryDuration] and [maxStoryDuration].
Duration storyReadingTime(String text) {
  final ms = _settleMs + _msPerWord * storyReadingWords(text);
  return Duration(
    milliseconds: ms.clamp(
      minStoryDuration.inMilliseconds,
      maxStoryDuration.inMilliseconds,
    ),
  );
}
