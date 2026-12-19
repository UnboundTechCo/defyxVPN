import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bumped when the desktop tray asks to connect or disconnect; the main
/// screen toggles the connection on each change.
final trayConnectionToggleTriggerProvider = StateProvider<int>((ref) => 0);
