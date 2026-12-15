/// Which process a Windows or Linux crash report came from.
enum CrashSource { app, dxcore, tunnel }

/// What kind of crash a Windows or Linux report is, by its wire name.
enum CrashType {
  exception,
  goFatal('go_fatal'),
  tunnelExit('tunnel_exit');

  const CrashType([this.wireName]);
  final String? wireName;
}
