import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What a tap on the tile (VpnTile) asked the app to do.
enum VpnTileAction { connect, disconnect }

/// The tile's request, waiting for the main screen. It carries it out as a
/// tap on the connect button would, and clears it.
final vpnTileActionProvider = StateProvider<VpnTileAction?>((ref) => null);
