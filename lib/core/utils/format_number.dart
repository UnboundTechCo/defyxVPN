String doubleFormatNumber(double value) {
  double rounded = double.parse(value.toStringAsFixed(1));

  if (rounded == rounded.toInt()) {
    return groupThousands('${rounded.toInt()}');
  }
  return rounded.toString();
}

String numFormatNumber(num value) {
  double rounded = double.parse(value.toStringAsFixed(1));

  if (rounded == rounded.toInt()) {
    return groupThousands('${rounded.toInt()}');
  }
  return rounded.toString();
}

/// Formats a speed in Mbps: whole numbers from 1 up, one decimal below 1.
String formatSpeed(num mbps) {
  if (!mbps.isFinite || mbps <= 0) return '0';
  final oneDecimal = double.parse(mbps.toStringAsFixed(1));
  if (oneDecimal == 0) return '0';
  if (oneDecimal < 1) return oneDecimal.toStringAsFixed(1);
  return groupThousands('${mbps.round()}');
}

/// [number] with commas between the thousands of its whole part: "1,140.25"
/// for "1140.25". Its digits after the point stay as they are.
String groupThousands(String number) {
  final point = number.indexOf('.');
  final whole = point < 0 ? number : number.substring(0, point);
  return whole.replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
        (match) => '${match[1]},',
      ) +
      number.substring(whole.length);
}
