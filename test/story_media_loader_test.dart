// Story media downloads: kept in a file and reused, nothing kept for a
// failed or oversized download, and a failure tried again next time.

import 'dart:io';

import 'package:defyx_vpn/features/stories/application/story_media_loader.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  late Directory folder;
  late int requests;

  setUp(() async {
    requests = 0;
    folder = await Directory.systemTemp.createTemp('story_media_test');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      requests++;
      final response = request.response;
      switch (request.uri.path) {
        case '/robot.webp':
          response.add(List.filled(100, 7));
        case '/big.mp4':
          response.add(List.filled(2000, 1));
        default:
          response.statusCode = HttpStatus.notFound;
      }
      response.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
    await folder.delete(recursive: true);
  });

  String url(String path) => 'http://127.0.0.1:${server.port}$path';
  StoryMediaLoader loader() =>
      StoryMediaLoader(folder: () async => folder, maxBytes: 1000);

  test('downloads once into a file with its extension', () async {
    final file = await loader().load(url('/robot.webp'));
    expect(file, isNotNull);
    expect(file!.path, endsWith('.webp'));
    expect(await file.length(), 100);

    // Another run finds the file and asks for nothing.
    final again = await loader().load(url('/robot.webp'));
    expect(again!.path, file.path);
    expect(requests, 1);
  });

  test('an oversized file is dropped and leaves nothing behind', () async {
    expect(await loader().load(url('/big.mp4')), isNull);
    final left = await folder.list(recursive: true).toList();
    expect(left.whereType<File>(), isEmpty);
  });

  test('a failure is tried again on the next load', () async {
    final media = loader();
    expect(await media.load(url('/missing.png')), isNull);
    expect(await media.load(url('/missing.png')), isNull);
    expect(requests, 2);
  });
}
