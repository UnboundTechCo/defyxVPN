/// What the store says about installing an update from inside the app.
enum InAppUpdateState {
  /// No in-app update: none is out, or the store can't run one here.
  none,

  /// A newer build can be installed in the app.
  available,

  /// A background download finished; it installs on restart.
  downloaded,
}

/// What came of asking for an update.
enum UpdateStep {
  /// The store is installing it now; the app will restart.
  installing,

  /// Downloaded in the background; [InAppUpdateGateway.installDownloaded]
  /// installs it.
  downloaded,

  /// The user said no in the store's own screen.
  declined,

  /// The in-app update could not run.
  failed,

  /// The store page was opened instead.
  openedStore,
}

/// A store's in-app update flow, such as Google Play's.
abstract interface class InAppUpdateGateway {
  Future<InAppUpdateState> check();

  /// Installs now, blocking the app until done (Play "immediate").
  Future<UpdateStep> installNow();

  /// Downloads while the app keeps running (Play "flexible").
  Future<UpdateStep> download();

  /// Restarts the app into the downloaded update.
  Future<void> installDownloaded();
}
