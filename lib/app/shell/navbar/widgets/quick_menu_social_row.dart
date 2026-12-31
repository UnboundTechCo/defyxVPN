import 'package:defyx_vpn/app/shell/navbar/widgets/social_icon_button.dart';
import 'package:defyx_vpn/core/config/telegram_channel.dart';
import 'package:defyx_vpn/core/theme/app_icon_paths.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// The quick menu's row of social links.
class QuickMenuSocialRow extends StatelessWidget {
  const QuickMenuSocialRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SocialIconButton(
            name: l10n.telegram,
            iconPath: AppIconPaths.telegramPath,
            url: telegramChannelUrl(l10n.localeName),
            iconWidth: 17.w,
            iconHeight: 17.w,
          ),
          SocialIconButton(
            name: 'Instagram',
            iconPath: AppIconPaths.instagramPath,
            url: 'https://instagram.com/defyxvpn',
            iconWidth: 24.w,
            iconHeight: 24.w,
          ),
          SocialIconButton(
            name: 'X',
            iconPath: AppIconPaths.xPath,
            url: 'https://x.com/defyxvpn',
            iconWidth: 20.w,
            iconHeight: 20.w,
          ),
          SocialIconButton(
            name: 'Facebook',
            iconPath: AppIconPaths.facebookPath,
            url: 'https://www.facebook.com/profile.php?id=61584237212686',
            enable: false,
          ),
          SocialIconButton(
            name: l10n.website,
            iconPath: AppIconPaths.websitePath,
            url: 'https://defyxvpn.com',
            iconWidth: 20.w,
            iconHeight: 20.w,
          ),
        ],
      ),
    );
  }
}
