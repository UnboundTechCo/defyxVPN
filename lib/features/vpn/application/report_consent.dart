/// The flowline methods passed to the core, wrapped with the user's
/// analytics consent, which decides whether the core shares what it finds
/// of each config on the network (connection reports, DXcore 6.6.6), and
/// what the app knows of the device (DXcore 6.6.7): the kind of [link] and
/// whether it is [powerSaving].
/// `{"methods": [...], "reports": true, "link": "wifi", "powerSaving": true}`;
/// `link` and `powerSaving` only when known and on. Anything other than a
/// methods array is passed as it is.
String withReportConsent(
  String methods, {
  required bool granted,
  String? link,
  bool powerSaving = false,
}) {
  if (!methods.trimLeft().startsWith('[')) return methods;
  final fields = [
    '"methods":$methods',
    '"reports":$granted',
    if (link != null) '"link":"$link"',
    if (powerSaving) '"powerSaving":true',
  ];
  return '{${fields.join(',')}}';
}
