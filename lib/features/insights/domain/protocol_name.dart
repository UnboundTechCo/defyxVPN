final _premium = RegExp(r'^PREMIUM\b');
final _spaces = RegExp(r'\s+');

/// The name a connection [method] is listed under in Insights. A Premium
/// method is called after its plan and location ("Premium 1M DE",
/// "Premium 30 SOS"); whatever follows, it is listed as PREMIUM. Other names
/// differ only in case or spaces when they are the same method.
String protocolName(String method) {
  final name = method.trim().replaceAll(_spaces, ' ').toUpperCase();
  return _premium.hasMatch(name) ? 'PREMIUM' : name;
}
