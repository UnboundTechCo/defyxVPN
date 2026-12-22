import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/app_update/domain/update_download.dart';
import 'package:dio/dio.dart';

/// Downloads an update file and keeps it only when its size and SHA-256 are
/// the ones FlowLine announced. A cut download resumes where it stopped.
///
/// Dart's HTTP goes through the tunnel while it is up (AppTraffic), so a
/// blocked mirror can still be reached when connected.
class UpdateFileDownloader {
  UpdateFileDownloader({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 30),
              receiveTimeout: const Duration(seconds: 60),
            ),
          );

  final Dio _dio;

  /// Saves [download] as [target], trying its mirrors in order; reports
  /// progress from 0 to 1. True when [target] holds the verified file.
  Future<bool> fetch(
    UpdateDownload download,
    File target, {
    void Function(double progress)? onProgress,
  }) async {
    if (await isVerified(download, target)) return true;
    final part = File('${target.path}.part');
    for (final url in download.urls) {
      try {
        await _fetchInto(url, part, download.size, onProgress);
        if (await _matches(download, part)) {
          await part.rename(target.path);
          return true;
        }
        AppLog.warning('Update file failed its hash check; trying next mirror');
        await _delete(part);
      } catch (e) {
        // No URL in the log: mirrors are not for the logs.
        AppLog.warning('Update download failed: ${e.runtimeType}');
      }
    }
    return false;
  }

  /// Whether [file] is [download]'s file, checked by size and SHA-256.
  Future<bool> isVerified(UpdateDownload download, File file) async =>
      await file.exists() && await _matches(download, file);

  Future<bool> _matches(UpdateDownload download, File file) async {
    if (await file.length() != download.size) return false;
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString() == download.sha256;
  }

  Future<void> _fetchInto(
    Uri url,
    File part,
    int size,
    void Function(double progress)? onProgress,
  ) async {
    var have = await part.exists() ? await part.length() : 0;
    if (have >= size) {
      await _delete(part);
      have = 0;
    }
    final response = await _dio.getUri<ResponseBody>(
      url,
      options: Options(
        responseType: ResponseType.stream,
        headers: have > 0 ? {'range': 'bytes=$have-'} : null,
        validateStatus: (status) => status == 200 || status == 206,
      ),
    );
    // 200 means the mirror ignored the range: it sends the whole file.
    if (response.statusCode == 200) have = 0;
    final sink = part.openWrite(
      mode: have > 0 ? FileMode.append : FileMode.write,
    );
    var received = have;
    try {
      await for (final chunk in response.data!.stream) {
        received += chunk.length;
        if (received > size) throw StateError('larger than announced');
        sink.add(chunk);
        onProgress?.call(received / size);
      }
    } finally {
      await sink.close();
    }
  }

  static Future<void> _delete(File file) async {
    try {
      await file.delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}
