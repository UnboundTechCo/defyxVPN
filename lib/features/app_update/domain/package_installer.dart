/// What came of handing a downloaded update to the system.
enum InstallResult {
  /// The installer runs; the app is replaced and starts again.
  started,

  /// The user must first allow installs (Android "unknown apps"); the
  /// settings page was opened. The file stays for the next try.
  needsPermission,

  /// The user turned it down (Windows' admin prompt).
  declined,

  /// It could not run.
  failed,
}

/// Installs a verified update file for one platform.
abstract interface class PackageInstaller {
  Future<InstallResult> install(String path);
}
