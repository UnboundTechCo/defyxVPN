import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/home/presentation/dialogs/privacy_notice/privacy_notice_style.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// The notice's icon and title.
class PrivacyNoticeHeader extends StatelessWidget {
  const PrivacyNoticeHeader({super.key, required this.bodySize});

  final double bodySize;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(20, 20, 20, 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: PrivacyNoticeStyle.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.privacy_tip_outlined,
              size: 20,
              color: PrivacyNoticeStyle.accent,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                AppLocalizations.of(context).privacyNoticeTitle,
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: bodySize * 1.3,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                  color: PrivacyNoticeStyle.titleColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A line that shows only while text is hidden past that edge.
class PrivacyNoticeEdgeDivider extends StatelessWidget {
  const PrivacyNoticeEdgeDivider({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 150),
      child: const ColoredBox(
        color: PrivacyNoticeStyle.dividerColor,
        child: SizedBox(height: 1),
      ),
    );
  }
}

/// A bullet with a hanging indent: wrapped lines start under the text, not
/// under the dot.
class PrivacyNoticeBullet extends StatelessWidget {
  const PrivacyNoticeBullet(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    const dot = 6.0;
    final firstLine = style.fontSize! * style.height!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: (firstLine - dot) / 2),
          child: Container(
            width: dot,
            height: dot,
            decoration: const BoxDecoration(
              color: PrivacyNoticeStyle.accent,
              shape: BoxShape.circle,
            ),
          ),
        ),
        SizedBox(width: 10),
        Expanded(child: Text(text, style: style)),
      ],
    );
  }
}
