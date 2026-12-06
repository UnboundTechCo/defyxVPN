final _firebaseProjectId = RegExp(r'^[a-z][a-z0-9-]{4,28}[a-z0-9]$');

/// The desktop HTTPS function lives alongside the mobile Crashlytics apps.
Uri? desktopCrashEndpoint(String? projectId) {
  final id = projectId?.trim();
  if (id == null || !_firebaseProjectId.hasMatch(id)) return null;
  return Uri.https('europe-west3-$id.cloudfunctions.net', '/desktopCrash');
}
