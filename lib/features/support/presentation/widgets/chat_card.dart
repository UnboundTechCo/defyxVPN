import 'dart:math' as math;

import 'package:defyx_vpn/shared/widgets/glass_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The chat's card of see-through glass: as tall as [child], from 200 up
/// to 560 of the height there is for it ([room]), and at most 420 wide. Shaded, so
/// its white text stays readable over the ad or the tips behind it.
class ChatCard extends StatelessWidget {
  const ChatCard({super.key, required this.room, required this.child});

  final double room;
  final Widget child;

  /// The widest the card gets.
  static const double maxWidth = 420;

  @override
  Widget build(BuildContext context) {
    final maxHeight = math.max(0.0, math.min(room, 560.h));
    // Tall enough to cover the tips card, even with only a notice in it.
    final minHeight = 200.h;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        minHeight: math.min(minHeight, maxHeight),
        maxHeight: maxHeight,
      ),
      child: GlassBox(
        key: const ValueKey('assistant-panel'),
        // As the tips card it opens over, so their corners meet.
        borderRadius: BorderRadius.circular(16.r),
        tint: 0.05,
        shade: 0.3,
        blur: 14,
        child: Material(type: MaterialType.transparency, child: child),
      ),
    );
  }
}
