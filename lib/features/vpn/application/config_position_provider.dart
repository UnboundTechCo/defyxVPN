import 'package:defyx_vpn/features/vpn/domain/config_position.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which config of the connected step is in use, as the core last said.
final configPositionProvider = StateProvider<ConfigPosition>(
  (ref) => const ConfigPosition(),
);
