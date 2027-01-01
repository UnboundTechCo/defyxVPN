import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

/// [day] in the app's language, as [pattern] says, or [fallback] where that
/// language has no names for it.
String chartDate(
  BuildContext context,
  DateTime day,
  String pattern,
  String fallback,
) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  try {
    return DateFormat(pattern, locale).format(day);
  } catch (_) {
    return fallback;
  }
}
