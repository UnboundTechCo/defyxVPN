import 'package:defyx_vpn/core/utils/truncate_text.dart';

/// The most characters of a connection method's name a row shows; longer
/// names end in "...".
const methodTitleMaxLength = 20;

/// [text] as a method row shows it: upper case, cut to
/// [methodTitleMaxLength] characters with "...". A cut title is wrapped in a
/// Unicode isolate so its "..." stays at the end of a Latin name in
/// right-to-left text.
String methodTitle(String text) {
  final upper = text.toUpperCase();
  final cut = truncateText(upper, methodTitleMaxLength);
  return cut == upper ? upper : '\u2068$cut\u2069';
}
