import 'dart:convert';
import 'dart:io';

import 'package:defyx_vpn/core/telemetry/crash/desktop/crash_firebase_project.dart';
import 'package:defyx_vpn/core/telemetry/crash/desktop/desktop_crash_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

const reportId = 'ba731eee5b854c1686ba0808690d3d74';
final project = DesktopCrashFirebaseProject.fromConfig(
  ' defyx-example ',
  'test-key',
)!;

Map<String, Object> queuedReport() => {
  'id': reportId,
  'platform': 'linux',
  'source': 'dxcore',
  'type': 'go_fatal',
  'fatal': true,
  'app_version': '5.17.2+345',
  'occurred_at': DateTime.now().toUtc().toIso8601String(),
  'frames': [
    {'symbol': 'Core.Run', 'file': 'main.go', 'line': 12},
  ],
};

void main() {
  test('desktop crashes only target Firebase HTTPS endpoints', () {
    expect(
      project.createReport(reportId).toString(),
      'https://firestore.googleapis.com/v1/projects/defyx-example/'
      'databases/(default)/documents/desktopCrashReports?documentId=$reportId',
    );
    expect(project.signUp.host, 'identitytoolkit.googleapis.com');
    expect(project.refresh.host, 'securetoken.googleapis.com');
    expect(project.signUp.queryParameters['key'], 'test-key');
    expect(DesktopCrashFirebaseProject.fromConfig('defyx-example', ''), isNull);
    expect(
      DesktopCrashFirebaseProject.fromConfig('defyx-example/path', 'test-key'),
      isNull,
    );
  });

  test(
    'converts an existing queued report and accepts a duplicate retry',
    () async {
      final requests = <Uri>[];
      final savedTokens = <String>[];
      final firestore = DesktopCrashFirestore(
        project: project,
        loadRefreshToken: () async => null,
        saveRefreshToken: (token) async => savedTokens.add(token),
      );
      final queued = queuedReport()..['exception_message'] = 'private text';
      final delivery = await firestore.upload(
        jsonEncode(queued),
        sharing: () => true,
        post: (uri, {required body, required contentType, token}) async {
          requests.add(uri);
          expect(contentType, ContentType.json);
          if (uri == project.signUp) {
            expect(token, isNull);
            expect(jsonDecode(body), {'returnSecureToken': true});
            return (
              status: 200,
              body: {
                'idToken': 'id-token',
                'refreshToken': 'refresh-token',
                'expiresIn': '3600',
              },
            );
          }
          expect(uri.queryParameters['documentId'], reportId);
          expect(token, 'id-token');
          final fields = jsonDecode(body)['fields'] as Map<String, dynamic>;
          expect(fields['frames'], {'stringValue': 'Core.Run main.go:12'});
          expect(fields['fatal'], {'booleanValue': true});
          expect(fields['occurred_at'], contains('timestampValue'));
          expect(fields, isNot(contains('exception_message')));
          return (
            status: 409,
            body: {
              'error': {'status': 'ALREADY_EXISTS'},
            },
          );
        },
      );
      expect(delivery, CrashDelivery.accepted);
      expect(savedTokens, ['refresh-token']);
      expect(requests, [project.signUp, project.createReport(reportId)]);
    },
  );

  test(
    'refreshes a stored session after a 401 and retries the same report',
    () async {
      final requests = <Uri>[];
      final savedTokens = <String>[];
      final firestore = DesktopCrashFirestore(
        project: project,
        loadRefreshToken: () async => 'stored-token',
        saveRefreshToken: (token) async => savedTokens.add(token),
      );
      final delivery = await firestore.upload(
        jsonEncode(queuedReport()),
        sharing: () => true,
        post: (uri, {required body, required contentType, token}) async {
          requests.add(uri);
          final firstSession = requests.length <= 2;
          if (uri == project.refresh) {
            expect(token, isNull);
            expect(contentType.mimeType, 'application/x-www-form-urlencoded');
            expect(Uri.splitQueryString(body), {
              'grant_type': 'refresh_token',
              'refresh_token': firstSession ? 'stored-token' : 'first-refresh',
            });
            return (
              status: 200,
              body: {
                'id_token': firstSession ? 'first-id' : 'second-id',
                'refresh_token': firstSession
                    ? 'first-refresh'
                    : 'second-refresh',
                'expires_in': '3600',
              },
            );
          }
          expect(uri, project.createReport(reportId));
          expect(token, firstSession ? 'first-id' : 'second-id');
          return (status: firstSession ? 401 : 503, body: <String, dynamic>{});
        },
      );
      expect(delivery, CrashDelivery.retry);
      expect(savedTokens, ['first-refresh', 'second-refresh']);
      expect(requests, [
        project.refresh,
        project.createReport(reportId),
        project.refresh,
        project.createReport(reportId),
      ]);
    },
  );

  test(
    'rejects unsanitized reports and skips network calls without consent',
    () async {
      final firestore = DesktopCrashFirestore(
        project: project,
        loadRefreshToken: () async => fail('Unexpected credential access'),
        saveRefreshToken: (_) async => fail('Unexpected credential write'),
      );
      Future<CrashFirebaseResponse> post(
        Uri uri, {
        required String body,
        required ContentType contentType,
        String? token,
      }) async => fail('Unexpected request');

      final invalid = queuedReport()
        ..['frames'] = [
          {'symbol': 'Core.Run', 'file': '/home/user/main.go', 'line': 12},
        ];
      expect(
        await firestore.upload(
          jsonEncode(invalid),
          sharing: () => true,
          post: post,
        ),
        CrashDelivery.invalidReport,
      );
      expect(
        await firestore.upload(
          jsonEncode(queuedReport()),
          sharing: () => false,
          post: post,
        ),
        CrashDelivery.retry,
      );
    },
  );
}
