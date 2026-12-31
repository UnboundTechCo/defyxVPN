import 'package:defyx_vpn/features/vpn/data/bridge/vpn_data_use_calls.dart';
import 'package:defyx_vpn/features/vpn/data/bridge/vpn_device_calls.dart';
import 'package:defyx_vpn/features/vpn/data/bridge/vpn_engine_calls.dart';
import 'package:defyx_vpn/features/vpn/data/bridge/vpn_flowline_calls.dart';
import 'package:defyx_vpn/features/vpn/data/bridge/vpn_move_calls.dart';
import 'package:defyx_vpn/features/vpn/data/bridge/vpn_rating_calls.dart';
import 'package:defyx_vpn/features/vpn/data/bridge/vpn_security_calls.dart';
import 'package:defyx_vpn/features/vpn/data/bridge/vpn_tunnel_calls.dart';
import 'package:flutter/services.dart';

/// The app's one door to the native side's `com.defyx.vpn` channel; each
/// group of calls lives in its own mixin.
class VpnBridge
    with
        VpnEngineCalls,
        VpnMoveCalls,
        VpnRatingCalls,
        VpnTunnelCalls,
        VpnFlowlineCalls,
        VpnDeviceCalls,
        VpnSecurityCalls,
        VpnDataUseCalls {
  VpnBridge._internal();
  static final VpnBridge _instance = VpnBridge._internal();
  factory VpnBridge() => _instance;

  final _methodChannel = MethodChannel('com.defyx.vpn');

  @override
  MethodChannel get vpnChannel => _methodChannel;
}
