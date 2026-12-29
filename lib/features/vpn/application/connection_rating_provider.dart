import 'package:defyx_vpn/features/vpn/application/vpn_ports.dart';
import 'package:defyx_vpn/features/vpn/domain/vpn_ports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Who is told how well the connection in use works; replaced in tests.
final connectionRatingPortProvider = Provider<ConnectionRatingPort>(
  (ref) => VpnPorts.rating,
);
