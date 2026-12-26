import 'package:defyx_vpn/core/telemetry/crash/crash_log_archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Where the crashes kept on the device are; tests override it.
final crashLogArchiveProvider = Provider<CrashLogArchive>(
  (ref) => CrashLogArchive.instance,
);

/// The crashes kept on the device, newest first, read when shown.
class CrashLogsNotifier extends AutoDisposeAsyncNotifier<List<CrashLog>> {
  @override
  Future<List<CrashLog>> build() => ref.read(crashLogArchiveProvider).crashes();

  /// Deletes them from the device.
  Future<void> clear() async {
    await ref.read(crashLogArchiveProvider).clear();
    state = const AsyncData([]);
  }
}

final crashLogsProvider =
    AsyncNotifierProvider.autoDispose<CrashLogsNotifier, List<CrashLog>>(
      CrashLogsNotifier.new,
    );

/// When a crash happened, in the device's time.
String crashTime(DateTime at) => DateFormat('yyyy-MM-dd HH:mm').format(at);

/// The crashes as one text to paste for support, each under its [title].
String crashLogsText(
  List<CrashLog> crashes,
  String Function(CrashLogKind kind) title,
) => crashes
    .map(
      (crash) => '${title(crash.kind)} · ${crashTime(crash.at)}\n${crash.text}',
    )
    .join('\n\n');
