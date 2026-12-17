/// The flowline methods passed to the core, wrapped with the user's
/// analytics consent, which decides whether the core shares what it finds
/// of each config on the network (connection reports, DXcore 6.6.6):
/// `{"methods": [...], "reports": true}`. Anything other than a methods
/// array is passed as it is.
String withReportConsent(String methods, {required bool granted}) {
  if (!methods.trimLeft().startsWith('[')) return methods;
  return '{"methods":$methods,"reports":$granted}';
}
