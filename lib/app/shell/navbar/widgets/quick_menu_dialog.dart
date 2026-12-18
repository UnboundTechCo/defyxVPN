import 'package:defyx_vpn/core/theme/app_icons.dart';
import 'package:defyx_vpn/core/theme/brand_icons.dart';
import 'package:defyx_vpn/shared/web_view/custom_webview_screen.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/introduction_dialog.dart';
import 'package:defyx_vpn/shared/widgets/quick_menu_item.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_divider.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_footer.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_insights_item.dart';
import 'package:defyx_vpn/app/shell/navbar/widgets/quick_menu_social_row.dart';
import 'package:defyx_vpn/core/navigation/app_routes.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:defyx_vpn/features/support/application/assistant_panel.dart';
import 'package:defyx_vpn/features/support/application/open_support.dart';
import 'package:defyx_vpn/shared/layout/nav_bar_metrics.dart';
import 'package:defyx_vpn/shared/web_view/open_link.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

class QuickMenuDialog extends StatefulWidget {
  const QuickMenuDialog({super.key});

  @override
  State<QuickMenuDialog> createState() => _QuickMenuDialogState();
}

class _QuickMenuDialogState extends State<QuickMenuDialog> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _version = '${packageInfo.version}+${packageInfo.buildNumber}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: 20.h),
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(color: Colors.transparent),
              ),
            ),
            Positioned(
              bottom: 90.h,
              right: 24.w,
              child: Material(
                borderRadius: BorderRadius.circular(12.r),
                color: const Color(0xFFd1d1d1),
                child: SizedBox(
                  width: 230.w,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      QuickMenuItem(
                        topBorderRadius: true,
                        autofocus: TvSupport.isTv,
                        title: l10n.introduction,
                        onTap: () {
                          Navigator.of(context).pop();
                          showCupertinoDialog(
                            context: context,
                            barrierDismissible: true,
                            builder: (ctx) => const IntroductionDialog(),
                          );
                        },
                      ),
                      const QuickMenuDivider(),
                      const QuickMenuInsightsItem(),
                      const QuickMenuDivider(),
                      QuickMenuItem(
                        title: l10n.privacyPolicy,
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CustomWebViewScreen(
                                url: 'https://defyxvpn.com/privacy-policy',
                                title: l10n.privacyPolicy,
                              ),
                            ),
                          );
                        },
                      ),
                      const QuickMenuDivider(),
                      QuickMenuItem(
                        title: l10n.termsAndConditions,
                        onTap: () {
                          Navigator.of(context).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CustomWebViewScreen(
                                url:
                                    'https://defyxvpn.com/terms-and-conditions',
                                title: l10n.termsAndConditions,
                              ),
                            ),
                          );
                        },
                      ),
                      const QuickMenuDivider(),
                      const QuickMenuSocialRow(),
                      const QuickMenuDivider(),
                      QuickMenuItem(
                        title: l10n.support,
                        leadingIcon: Icon(
                          Icons.support_agent,
                          size: 18.w,
                          color: Colors.black,
                        ),
                        // The assistant's chat over the home screen where it
                        // has its button; otherwise, and on TV (where typing
                        // is hard), the web form.
                        onTap: () async {
                          final router = GoRouter.of(context);
                          final providers = ProviderScope.containerOf(
                            context,
                            listen: false,
                          );
                          Navigator.of(context).pop();
                          if (!NavBarMetrics.hasAssistantButton) {
                            await SupportEntry.openForm(title: l10n.support);
                          } else {
                            router.go(DefyxVPNRoutes.main.route);
                            providers
                                    .read(assistantOpenProvider.notifier)
                                    .state =
                                true;
                          }
                        },
                      ),
                      const QuickMenuDivider(),
                      QuickMenuItem(
                        title: l10n.marketplace,
                        leadingIcon: AppIcons.shop(
                          width: 18.w,
                          height: 18.w,
                          colorFilter: const ColorFilter.mode(
                            Colors.black,
                            BlendMode.srcIn,
                          ),
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                          await openLink(
                            'https://market.defyxvpn.com',
                            title: l10n.marketplace,
                          );
                        },
                      ),
                      const QuickMenuDivider(),
                      QuickMenuItem(
                        title: l10n.telegramBot,
                        leadingIcon: BrandIcons.telegramBot(
                          width: 18.w,
                          height: 18.w,
                        ),
                        onTap: () async {
                          Navigator.of(context).pop();
                          await openLink(
                            'https://t.me/DefyxVPN_bot',
                            title: l10n.telegramBot,
                          );
                        },
                      ),
                      const QuickMenuDivider(),
                      QuickMenuFooter(version: _version),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
