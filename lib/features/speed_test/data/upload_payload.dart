import 'dart:math';
import 'dart:typed_data';

import 'package:defyx_vpn/features/speed_test/domain/speed_measurement_config.dart';

/// Upload bodies for the speed test.
abstract final class UploadPayload {
  /// Upload body of [bytes] bytes: one random chunk repeated, which is cheap
  /// to build even for large sizes.
  static Uint8List create(int bytes) {
    if (bytes <= 0) return Uint8List(0);
    final random = Random();
    final block = Uint8List(min(bytes, SpeedMeasurementConfig.uploadChunkSize));
    for (var i = 0; i < block.length; i++) {
      block[i] = random.nextInt(256);
    }
    final payload = Uint8List(bytes);
    for (var offset = 0; offset < bytes; offset += block.length) {
      payload.setRange(offset, min(offset + block.length, bytes), block);
    }
    return payload;
  }

  /// [payload] in upload-sized chunks.
  static Stream<List<int>> chunked(Uint8List payload) async* {
    const chunkSize = SpeedMeasurementConfig.uploadChunkSize;
    for (var offset = 0; offset < payload.length; offset += chunkSize) {
      yield Uint8List.sublistView(
        payload,
        offset,
        min(offset + chunkSize, payload.length),
      );
    }
  }
}
