import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// The way a message reads, from its own words rather than the app's
/// language: an English message in the Persian app runs left to right, with
/// its full stop at the end, and a Persian one in the English app the other
/// way round.
TextDirection chatTextDirection(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
