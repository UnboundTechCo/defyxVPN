import 'dart:io';

typedef CrashFirebaseResponse = ({int status, Map<String, dynamic> body});
typedef CrashFirebasePost =
    Future<CrashFirebaseResponse> Function(
      Uri uri, {
      required String body,
      required ContentType contentType,
      String? token,
    });

enum CrashDelivery { accepted, invalidReport, retry }

/// The Firebase project Windows and Linux crash reports go to, and its
/// endpoints.
class DesktopCrashFirebaseProject {
  const DesktopCrashFirebaseProject._(this.id, this.apiKey);

  final String id;
  final String apiKey;
  static const collection = 'desktopCrashReports';
  static final _projectId = RegExp(r'^[a-z][a-z0-9-]{4,28}[a-z0-9]$');

  static DesktopCrashFirebaseProject? fromConfig(
    String? projectId,
    String? apiKey,
  ) {
    final id = projectId?.trim();
    final key = apiKey?.trim();
    if (id == null || !_projectId.hasMatch(id) || key == null || key.isEmpty) {
      return null;
    }
    return DesktopCrashFirebaseProject._(id, key);
  }

  static String? refreshTokenKey(String? projectId) {
    final id = projectId?.trim();
    return id == null || !_projectId.hasMatch(id)
        ? null
        : 'desktop_crash_firestore_refresh_$id';
  }

  String get refreshStorageKey => refreshTokenKey(id)!;

  Uri get signUp => Uri.https(
    'identitytoolkit.googleapis.com',
    '/v1/accounts:signUp',
    {'key': apiKey},
  );

  Uri get refresh =>
      Uri.https('securetoken.googleapis.com', '/v1/token', {'key': apiKey});

  Uri createReport(String reportId) => Uri.https(
    'firestore.googleapis.com',
    '/v1/projects/$id/databases/(default)/documents/$collection',
    {'documentId': reportId},
  );
}
