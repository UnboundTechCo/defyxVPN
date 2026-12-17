import 'dart:async';
import 'dart:io';

import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/features/stories/domain/story_look.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

/// Loads stories' pictures and videos into files.
abstract interface class StoryMediaSource {
  /// The file for [url], or null when it can't be had.
  Future<File?> load(String url);
}

final storyMediaProvider = Provider<StoryMediaSource>(
  (ref) => StoryMediaLoader(),
);

/// Downloads with Dart's own HTTP client, so the app's traffic routing
/// (`AppTraffic`) applies as for every other request: through the tunnel
/// while connected. Native players would fetch around it on some
/// platforms. Files stay in the temp folder, so a story loads once.
class StoryMediaLoader implements StoryMediaSource {
  StoryMediaLoader({
    Future<Directory> Function()? folder,
    this.maxBytes = 25 * 1024 * 1024,
  }) : _folder = folder ?? getTemporaryDirectory;

  /// The most a story file may weigh.
  final int maxBytes;

  /// The longest a download may stall.
  static const timeout = Duration(seconds: 20);

  final Future<Directory> Function() _folder;
  final Map<String, Future<File?>> _loading = {};

  @override
  Future<File?> load(String url) =>
      _loading[url] ??= _download(url).then((file) {
        // A failure may pass (a blocked network, a short outage): try again
        // next time rather than remember it.
        if (file == null) _loading.remove(url);
        return file;
      });

  Future<File?> _download(String url) async {
    final client = HttpClient()..connectionTimeout = timeout;
    File? part;
    try {
      final folder = Directory('${(await _folder()).path}/stories');
      final file = File('${folder.path}/${_fileName(url)}');
      if (await file.exists() && await file.length() > 0) return file;
      await folder.create(recursive: true);
      final request = await client.getUrl(Uri.parse(url)).timeout(timeout);
      final response = await request.close().timeout(timeout);
      if (response.statusCode != HttpStatus.ok ||
          response.contentLength > maxBytes) {
        return null;
      }
      part = File('${file.path}.part');
      final sink = part.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.timeout(timeout)) {
          received += chunk.length;
          if (received > maxBytes) throw const FileSystemException('too big');
          sink.add(chunk);
        }
      } finally {
        await sink.close();
      }
      return await part.rename(file.path);
    } catch (e) {
      AppLog.error('Story media not loaded: $e');
      if (part != null && await part.exists()) await part.delete();
      return null;
    } finally {
      client.close(force: true);
    }
  }

  /// A name from the address, keeping the extension the players go by.
  static String _fileName(String url) {
    final path = Uri.parse(url).path;
    final dot = path.lastIndexOf('.');
    final extension = dot >= 0 && path.length - dot <= 6
        ? path.substring(dot).toLowerCase()
        : '';
    final safe = RegExp(r'^\.[a-z0-9]+$').hasMatch(extension) ? extension : '';
    return '${fnv1a(url).toRadixString(16)}-${url.length}$safe';
  }
}
