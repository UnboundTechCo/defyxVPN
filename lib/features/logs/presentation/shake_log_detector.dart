import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// A utility widget that can be used to add shake-to-show-logs functionality to any screen
class ShakeLogDetector extends ConsumerStatefulWidget {
  final Widget child;

  const ShakeLogDetector({super.key, required this.child});

  @override
  ConsumerState<ShakeLogDetector> createState() => _ShakeLogDetectorState();
}

class _ShakeLogDetectorState extends ConsumerState<ShakeLogDetector> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
