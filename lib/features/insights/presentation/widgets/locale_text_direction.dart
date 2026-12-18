import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// The app language's text direction, also inside a part laid out left to
/// right: menus and their like never change sides, only their text follows
/// the language.
TextDirection localeTextDirection(BuildContext context) =>
    Bidi.isRtlLanguage(Localizations.localeOf(context).languageCode)
    ? TextDirection.rtl
    : TextDirection.ltr;
