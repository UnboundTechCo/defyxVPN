import 'package:defyx_vpn/core/platform/animation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Points down when closed and up when open.
class MethodChevron extends StatelessWidget {
  const MethodChevron({super.key, required this.expanded});

  final bool expanded;

  @override
  Widget build(BuildContext context) {
    return AnimatedRotation(
      turns: expanded ? 0.5 : 0,
      duration: AnimationService().adjustDuration(
        const Duration(milliseconds: 200),
      ),
      child: Icon(Icons.expand_more, size: 22.sp, color: Colors.grey[400]),
    );
  }
}
