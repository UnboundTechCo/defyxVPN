import 'dart:io';

import 'package:defyx_vpn/features/speed_test/data/speed_test_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_speed_server.dart';
import 'package:defyx_vpn/features/speed_test/data/speed_test_exceptions.dart';

void main() {
  late FakeSpeedServer server;
  final clients = <SpeedTestClient>[];

  Future<SpeedTestClient> client({
    CancelToken? cancelToken,
    bool viaProxy = false,
    int? proxyPort,
  }) async {
    final c = await SpeedTestClient.create(
      cancelToken: cancelToken ?? CancelToken(),
      routeThroughVpnProxy: viaProxy,
      baseUrl: server.baseUrl,
      proxyHost: '127.0.0.1',
      proxyPort: proxyPort ?? await closedPort(),
    );
    clients.add(c);
    return c;
  }

  setUpAll(() => HttpOverrides.global = null);

  setUp(() async {
    server = FakeSpeedServer();
    await server.start();
  });

  tearDown(() async {
    for (final c in clients) {
      c.close();
    }
    clients.clear();
    await server.close();
  });

  test('downloads, uploads and pings against the server', () async {
    final c = await client();
    final chunks = <int>[];

    final download = await c.download(200000, 'm1', onChunk: chunks.add);
    expect(download.bytes, 200000);
    expect(chunks.fold<int>(0, (a, b) => a + b), 200000);
    expect(download.mbps, greaterThan(0));

    final payload = SpeedTestClient.createPayload(300000);
    final upload = await c.upload(payload, 'm1');
    expect(upload.bytes, 300000);
    expect(server.uploads, [300000]);

    final ping = await c.measureLatency('m1');
    expect(ping, greaterThan(Duration.zero));
    expect(c.viaVpnProxy, isFalse);
  });

  test('goes through the VPN proxy when asked and it is reachable', () async {
    final proxy = CountingProxy();
    await proxy.start();
    addTearDown(proxy.close);

    final c = await client(viaProxy: true, proxyPort: proxy.port);
    expect(c.viaVpnProxy, isTrue);

    await c.measureLatency('m2');
    final sample = await c.download(50000, 'm2');
    expect(sample.bytes, 50000);
    expect(proxy.forwarded, 2);
  });

  test('falls back to a direct connection when the proxy is down', () async {
    final c = await client(viaProxy: true);
    expect(c.viaVpnProxy, isFalse);
    expect((await c.download(1000, 'm3')).bytes, 1000);
  });

  test('retries once when rate limited (429)', () async {
    server.failNext.add(429);
    final c = await client();
    final sample = await c.download(1000, 'm4');
    expect(sample.bytes, 1000);
    expect(server.requests.length, 2);
  });

  test('error responses are never counted as data', () async {
    server.failNext.addAll([429, 429]);
    final c = await client();
    await expectLater(c.download(1000, 'm5'), throwsA(isA<DioException>()));

    server.failNext.add(403);
    await expectLater(c.download(1000, 'm5'), throwsA(isA<DioException>()));
  });

  test('a short body is rejected', () async {
    server.bodyShare = 0.5;
    final c = await client();
    await expectLater(
      c.download(10000, 'm6'),
      throwsA(isA<SpeedTestException>()),
    );
  });

  test('cancelling stops a download that is streaming', () async {
    server.slow = true;
    final token = CancelToken();
    final c = await client(cancelToken: token);

    var received = 0;
    final download = c.download(
      1000000,
      'm7',
      onChunk: (bytes) {
        received += bytes;
        if (!token.isCancelled) token.cancel();
      },
    );

    final stopwatch = Stopwatch()..start();
    await expectLater(download, throwsA(anything));
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
    expect(received, lessThan(1000000));
  });

  test('a branch ends its own requests and no others', () async {
    server.slow = true;
    final c = await client();
    final stop = c.branch();
    final download = c.download(1000000, 'm8', stop: stop);
    final ended = expectLater(download, throwsA(isA<DioException>()));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    stop.cancel();
    await ended;
    await server.idle();

    expect(await c.measureLatency('m8'), greaterThan(Duration.zero));
  });

  test('cancelling the run cancels its branches', () async {
    final token = CancelToken();
    final stop = (await client(cancelToken: token)).branch();
    token.cancel();
    await pumpEventQueue();
    expect(stop.isCancelled, isTrue);
  });

  test('createPayload builds bodies of the exact size', () {
    expect(SpeedTestClient.createPayload(0), isEmpty);
    expect(SpeedTestClient.createPayload(10), hasLength(10));
    expect(SpeedTestClient.createPayload(100001), hasLength(100001));
  });
}
