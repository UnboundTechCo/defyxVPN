import 'package:defyx_vpn/features/settings/domain/country_names.dart';
import 'package:defyx_vpn/features/settings/domain/settings_item.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A plan's SOS method holds every config the user has on one of its
/// servers, not every location, so it keeps the name users know it by.
/// The plan's own config shows as its subscription link rather than the
/// plan's name again. Countries show by their full name.
String methodLocationTitle(
  BuildContext context,
  SettingsItem item, {
  required bool isMain,
}) {
  if (item.isSos) return 'SOS';
  if (isMain) return AppLocalizations.of(context).settingsMethodsSubscription;
  final country = item.country;
  if (country == null) return item.title;
  final language = Localizations.localeOf(context).languageCode;
  return CountryNames.of(country, language) ?? country;
}

/// A location's flag (the unknown-country flag for ones without), a link
/// for the plan's own config, or a lifebuoy for the SOS backup, so the
/// names line up.
class MethodLocationLeading extends StatelessWidget {
  const MethodLocationLeading(this.item, {super.key, required this.isMain});

  final SettingsItem item;
  final bool isMain;

  @override
  Widget build(BuildContext context) {
    final width = 24.w;
    final height = width * 3 / 4;
    if (item.isSos || isMain) {
      return SizedBox(
        width: width,
        height: height,
        child: Icon(
          item.isSos ? Icons.support : Icons.link,
          size: height,
          color: Colors.grey[400],
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(3.r),
      child: SvgPicture.asset(
        CountryNames.flagAsset(item.country ?? ''),
        width: width,
        height: height,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
      ),
    );
  }
}
