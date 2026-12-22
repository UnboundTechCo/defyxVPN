import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:defyx_vpn/features/app_update/data/update_file_downloader.dart';
import 'package:defyx_vpn/features/app_update/domain/update_download.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:version/version.dart';

/// Serves [bytes] at every path; honours Range unless [ignoreRange].
class _FileServer {
  _FileServer(this.bytes);

  Uint8List bytes;
  bool ignoreRange = false;
  final ranges = <String?>[];
  late final HttpServer _server;

  Uri url(String name) => Uri.parse('http://127.0.0.1:${_server.port}/$name');

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((request) async {
      final range = request.headers.value(HttpHeaders.rangeHeader);
      ranges.add(range);
      final from = range == null || ignoreRange
          ? 0
          : int.parse(range.substring('bytes='.length).split('-').first);
      request.response
        ..statusCode = from > 0 ? 206 : 200
        ..add(bytes.sublist(from));
      await request.response.close();
    });
  }

  Future<void> close() => _server.close(force: true);
}

void main() {
  final bytes = Uint8List.fromList(List.generate(5000, (i) => i % 251));
  late _FileServer server;
  late Directory dir;
  late File target;

  UpdateDownload downloadOf(List<Uri> urls, {Uint8List? content}) =>
      UpdateDownload(
        version: Version(6, 7, 0),
        urls: urls,
        sha256: sha256.convert(content ?? bytes).toString(),
        size: (content ?? bytes).length,
      );

  setUp(() async {
    server = _FileServer(bytes);
    await server.start();
    dir = await Directory.systemTemp.createTemp('update_download_test');
    target = File('${dir.path}/defyx-6.7.0.apk');
  });

  tearDown(() async {
    await server.close();
    await dir.delete(recursive: true);
  });

  test('saves a file whose hash matches and reports progress', () async {
    final progress = <double>[];
    final ok = await UpdateFileDownloader().fetch(
      downloadOf([server.url('a')]),
      target,
      onProgress: progress.add,
    );

    expect(ok, isTrue);
    expect(await target.readAsBytes(), bytes);
    expect(progress.last, 1.0);
    expect(File('${target.path}.part').existsSync(), isFalse);
  });

  test('a file with the wrong hash is thrown away', () async {
    final download = downloadOf([
      server.url('a'),
    ], content: Uint8List.fromList(List.filled(5000, 7)));

    expect(await UpdateFileDownloader().fetch(download, target), isFalse);
    expect(target.existsSync(), isFalse);
    expect(File('${target.path}.part').existsSync(), isFalse);
  });

  test('a failing mirror falls through to the next one', () async {
    final download = downloadOf([
      Uri.parse('http://127.0.0.1:1/unreachable'),
      server.url('b'),
    ]);

    expect(await UpdateFileDownloader().fetch(download, target), isTrue);
    expect(await target.readAsBytes(), bytes);
  });

  test('a cut download resumes where it stopped', () async {
    await File('${target.path}.part').writeAsBytes(bytes.sublist(0, 2000));

    expect(
      await UpdateFileDownloader().fetch(downloadOf([server.url('a')]), target),
      isTrue,
    );
    expect(server.ranges, ['bytes=2000-']);
    expect(await target.readAsBytes(), bytes);
  });

  test('a mirror that ignores the range sends it whole', () async {
    server.ignoreRange = true;
    await File('${target.path}.part').writeAsBytes(bytes.sublist(0, 2000));

    expect(
      await UpdateFileDownloader().fetch(downloadOf([server.url('a')]), target),
      isTrue,
    );
    expect(await target.readAsBytes(), bytes);
  });

  test('more bytes than announced is refused', () async {
    final download = UpdateDownload(
      version: Version(6, 7, 0),
      urls: [server.url('a')],
      sha256: sha256.convert(bytes).toString(),
      size: 100,
    );

    expect(await UpdateFileDownloader().fetch(download, target), isFalse);
    expect(target.existsSync(), isFalse);
  });

  test('an already verified file is not downloaded again', () async {
    await target.writeAsBytes(bytes);

    expect(
      await UpdateFileDownloader().fetch(downloadOf([server.url('a')]), target),
      isTrue,
    );
    expect(server.ranges, isEmpty);
  });
}
