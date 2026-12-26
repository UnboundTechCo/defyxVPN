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
    return SizedBox(
      height: 44,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          SocialIconButton(
            iconPath: AppIconPaths.telegramPath,
            url: telegramChannelUrl(AppLocalizations.of(context).localeName),
            iconWidth: 17.w,
            iconHeight: 17.w,
          ),
          SocialIconButton(
            iconPath: AppIconPaths.instagramPath,
            url: 'https://instagram.com/defyxvpn',
            iconWidth: 24.w,
            iconHeight: 24.w,
          ),
          SocialIconButton(
            iconPath: AppIconPaths.xPath,
            url: 'https://x.com/defyxvpn',
            iconWidth: 20.w,
            iconHeight: 20.w,
          ),
          SocialIconButton(
            iconPath: AppIconPaths.facebookPath,
            url: 'https://www.facebook.com/profile.php?id=61584237212686',
            enable: false,
          ),
          SocialIconButton(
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
