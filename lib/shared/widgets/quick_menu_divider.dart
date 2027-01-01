import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The line between two quick menu entries.
class QuickMenuDivider extends StatelessWidget {
  const QuickMenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1.h, thickness: 1, color: const Color(0x8080808C));
  }
}
