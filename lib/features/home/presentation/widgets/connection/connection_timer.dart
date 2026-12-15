import 'dart:async';

import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// [seconds] as `hh:mm:ss`.
String formatElapsed(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final secs = seconds % 60;
  return "${hours.toString().padLeft(2, '0')}:"
      "${minutes.toString().padLeft(2, '0')}:"
      "${secs.toString().padLeft(2, '0')}";
}

/// How long the VPN has been connected, counted from [connectedAt] (kept
/// by the connection state, so it survives the screen and the app being
/// rebuilt) and redrawn every second.
class ConnectionTimer extends StatefulWidget {
  const ConnectionTimer({super.key, required this.connectedAt});

  final DateTime connectedAt;

  @override
  State<ConnectionTimer> createState() => _ConnectionTimerState();
}

class _ConnectionTimerState extends State<ConnectionTimer> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elapsed = DateTime.now().difference(widget.connectedAt);
    return Text(
      formatElapsed(elapsed.isNegative ? 0 : elapsed.inSeconds),
      style: TextStyle(
        color: Colors.white,
        fontSize: 16.sp,
        fontFamily: AppTheme.fontFamily,
        fontWeight: FontWeight.w500,
        letterSpacing: 2.0,
      ),
    );
  }
}
