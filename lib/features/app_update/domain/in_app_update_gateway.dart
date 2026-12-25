import 'package:flutter/foundation.dart';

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

/// An update flow inside the app: Google Play's, or the app's own for
/// builds installed outside a store.
abstract interface class InAppUpdateGateway {
  Future<InAppUpdateState> check();

  /// The download's progress from 0 to 1 while the app itself downloads;
  /// null otherwise (Play shows its own).
  ValueListenable<double?> get progress;

  /// The size in bytes the user will download, when the app knows it.
  Future<int?> downloadSize();

  /// Installs now, blocking the app until done (Play "immediate").
  Future<UpdateStep> installNow();

  /// Downloads while the app keeps running (Play "flexible").
  Future<UpdateStep> download();

  /// Restarts the app into the downloaded update.
  Future<UpdateStep> installDownloaded();
}
