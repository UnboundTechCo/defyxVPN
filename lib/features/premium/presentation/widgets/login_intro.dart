import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/premium/application/premium_provider.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// What a login page starts with: what the login is for, and above it, for
/// somebody who has Premium from an imported file, that it works without one.
class LoginIntro extends ConsumerWidget {
  const LoginIntro(this.description, {super.key});

  final String description;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = TextStyle(
      fontSize: (16.0 * (1.sw / 375.0)).clamp(14.0, 18.0).toDouble(),
      fontFamily: AppTheme.fontFamily,
      color: Colors.black.withValues(alpha: 0.5),
      height: 1.4,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ref.watch(premiumFromFileProvider)) ...[
          _FromFileNote(style: style.copyWith(color: Colors.black87)),
          SizedBox(height: 20.h),
        ],
        Text(description, style: style),
      ],
    );
  }
}

class _FromFileNote extends StatelessWidget {
  const _FromFileNote({required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F2F2),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        spacing: 12.w,
        children: [
          AppIcons.premium(width: 24.w, height: 24.w),
          Expanded(
            child: Text(
              AppLocalizations.of(context).premiumFromFileNote,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
