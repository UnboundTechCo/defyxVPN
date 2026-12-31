/// The flowline methods passed to the core, wrapped with the user's
/// analytics consent, which decides whether the core shares what it finds
/// of each config on the network (connection reports, DXcore 6.6.6), with
/// what the app knows of the device (DXcore 6.6.7): the kind of [link] and
/// whether it is [powerSaving], and with the user's choice of
/// [qualityChecks], which the core makes only when it is told to.
/// `{"methods": [...], "reports": true, "link": "wifi", "powerSaving": true,
/// "qualityChecks": true}`; `link` only when known, `powerSaving` and
/// `qualityChecks` only when true.
/// Anything other than a methods array is passed as it is.
String withReportConsent(
  String methods, {
  required bool granted,
  String? link,
  bool powerSaving = false,
  bool qualityChecks = false,
}) {
  if (!methods.trimLeft().startsWith('[')) return methods;
  final fields = [
    '"methods":$methods',
    '"reports":$granted',
    if (link != null) '"link":"$link"',
    if (powerSaving) '"powerSaving":true',
    if (qualityChecks) '"qualityChecks":true',
  ];
  return '{${fields.join(',')}}';
}
