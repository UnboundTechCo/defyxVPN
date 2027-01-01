import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// Stands in for the system's file picker and gives [file], or nothing, as
/// when the user closes it.
class FakeFilePicker extends FilePickerPlatform {
  PlatformFile? file;
  final askedFor = <List<String>?>[];

  @override
  Future<PlatformFile?> pickFile({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    askedFor.add(allowedExtensions);
    return file;
  }
}

final class FakePickedFile extends PlatformFile {
  FakePickedFile(this._bytes, {int? size}) : _size = size ?? _bytes.length;

  final List<int> _bytes;
  final int _size;

  @override
  String get name => 'flowline_5.dfx';

  @override
  Future<int?> length() async => _size;

  @override
  Future<Uint8List> readAsBytes() async => Uint8List.fromList(_bytes);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
