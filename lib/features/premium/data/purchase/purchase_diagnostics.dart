import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/core/telemetry/crash/crash_reporting_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Writes one line per purchase stage to the crash log ("[IAP] ..."), and
/// records a non-fatal error when a stage failed. One [correlationId] ties
/// the lines of a session together.
class PurchaseDiagnostics {
  PurchaseDiagnostics(this.correlationId);

  final String correlationId;

  /// Logs [stage] in the background.
  void log(String stage, {String? productId, Object? error, String? outcome}) {
    unawaited(_write(stage, productId, error, outcome));
  }

  Future<void> _write(
    String stage,
    String? productId,
    Object? error,
    String? outcome,
  ) async {
    var appVersion = 'unknown';
    var buildNumber = 'unknown';
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion = packageInfo.version;
      buildNumber = packageInfo.buildNumber;
    } catch (_) {}

    final fields = purchaseDiagnosticFields(
      correlationId: correlationId,
      stage: stage,
      appVersion: appVersion,
      buildNumber: buildNumber,
      os: Platform.operatingSystem,
      osVersion: Platform.operatingSystemVersion,
      productId: productId,
      outcome: outcome,
      error: error,
    );

    final message = '[IAP] ${fields.join(' ')}';
    final crashReporting = CrashReportingService();
    await crashReporting.log(message);
    if (error != null) {
      await crashReporting.recordError(
        StateError('IAP stage failed: $stage'),
        StackTrace.current,
        reason: message,
      );
    }
  }
}

/// The fields of one "[IAP]" log line, in order.
List<String> purchaseDiagnosticFields({
  required String correlationId,
  required String stage,
  required String appVersion,
  required String buildNumber,
  required String os,
  required String osVersion,
  String? productId,
  String? outcome,
  Object? error,
}) {
  final fields = <String>[
    'correlation_id=$correlationId',
    'stage=$stage',
    'app_version=$appVersion',
    'build=$buildNumber',
    'os=$os',
    'os_version="$osVersion"',
    if (productId != null) 'product_id=$productId',
    if (outcome != null) 'outcome="$outcome"',
  ];

  if (error is IAPError) {
    fields.addAll(<String>[
      'error_source=${error.source}',
      'error_code=${error.code}',
      'error_message="${error.message}"',
      if (error.details != null) 'error_details="${error.details}"',
    ]);
  } else if (error is PlatformException) {
    fields.addAll(<String>[
      'error_code=${error.code}',
      if (error.message != null) 'error_message="${error.message}"',
      if (error.details != null) 'error_details="${error.details}"',
    ]);
  } else if (error is DioException) {
    fields.addAll(<String>[
      'backend_http_status=${error.response?.statusCode ?? 'none'}',
      'error_type=${error.type.name}',
    ]);
  } else if (error != null) {
    fields.add('error_type=${error.runtimeType}');
  }
  return fields;
}
