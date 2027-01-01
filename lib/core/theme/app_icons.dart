import 'package:defyx_vpn/core/theme/app_icon_paths.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The app's own icons. Social and brand icons are in BrandIcons, paths in
/// AppIconPaths.
class AppIcons {
  static SvgPicture logo({double? width, double? height}) =>
      _svg(AppIconPaths.logoPath, width, height);

  static SvgPicture defyxCheck({double? width, double? height}) =>
      _svg(AppIconPaths.defyxCheckPath, width, height);

  static SvgPicture defyxLoading({double? width, double? height}) =>
      _svg(AppIconPaths.defyxLoadingPath, width, height);

  static SvgPicture defyxStandby({double? width, double? height}) =>
      _svg(AppIconPaths.defyxStandbyPath, width, height);

  static SvgPicture defyxReload({double? width, double? height}) =>
      _svg(AppIconPaths.defyxReloadPath, width, height);

  static SvgPicture defyxError({double? width, double? height}) =>
      _svg(AppIconPaths.defyxErrorPath, width, height);

  static SvgPicture wifi({double? width, double? height}) =>
      _svg(AppIconPaths.wifiPath, width, height);

  static SvgPicture arrowRight({double? width, double? height}) =>
      _svg(AppIconPaths.arrowRightPath, width, height);

  static SvgPicture arrowLeft({
    double? width,
    double? height,
    ColorFilter? colorFilter,
  }) {
    return SvgPicture.asset(
      AppIconPaths.arrowLeftPath,
      width: width,
      height: height,
      colorFilter: colorFilter,
      excludeFromSemantics: true,
    );
  }

  static SvgPicture noWifi({double? width, double? height}) =>
      _svg(AppIconPaths.noWifiPath, width, height);

  static SvgPicture shield({double? width, double? height}) =>
      _svg(AppIconPaths.shieldPath, width, height);

  static SvgPicture share({double? width, double? height}) =>
      _svg(AppIconPaths.sharePath, width, height);

  static SvgPicture speedTest({double? width, double? height}) =>
      _svg(AppIconPaths.speedTestPath, width, height);

  static SvgPicture copy({double? width, double? height}) =>
      _svg(AppIconPaths.copyPath, width, height);

  static SvgPicture chevronLeft({double? width, double? height, Color? color}) {
    return SvgPicture.asset(
      AppIconPaths.chevronLeftPath,
      width: width,
      height: height,
      excludeFromSemantics: true,
    );
  }

  static SvgPicture info({
    double? width,
    double? height,
    ColorFilter? colorFilter,
  }) {
    return SvgPicture.asset(
      AppIconPaths.infoPath,
      width: width,
      height: height,
      colorFilter: colorFilter,
      excludeFromSemantics: true,
    );
  }

  static SvgPicture checkCircle({double? width, double? height}) =>
      _svg(AppIconPaths.checkCirclePath, width, height);

  static SvgPicture importConfig({double? width, double? height}) =>
      _svg(AppIconPaths.importConfigPath, width, height);

  static SvgPicture vpnCloud({double? width, double? height}) =>
      _svg(AppIconPaths.vpnCloudPath, width, height);

  static SvgPicture shop({
    double? width,
    double? height,
    ColorFilter? colorFilter,
  }) {
    return SvgPicture.asset(
      AppIconPaths.shopPath,
      width: width,
      height: height,
      colorFilter: colorFilter,
      excludeFromSemantics: true,
    );
  }

  static SvgPicture premium({double? width, double? height}) =>
      _svg(AppIconPaths.premiumPath, width, height);

  static SvgPicture premiumVerified({double? width, double? height}) =>
      _svg(AppIconPaths.premiumVerifiedPath, width, height);

  static SvgPicture jump({double? width, double? height}) =>
      _svg(AppIconPaths.jumpPath, width, height);

  static SvgPicture market({double? width, double? height}) =>
      _svg(AppIconPaths.marketPath, width, height);

  static SvgPicture money({double? width, double? height}) =>
      _svg(AppIconPaths.moneyPath, width, height);

  static SvgPicture crown({double? width, double? height}) =>
      _svg(AppIconPaths.crownPath, width, height);

  static SvgPicture user({
    double? width,
    double? height,
    ColorFilter? colorFilter,
  }) {
    return SvgPicture.asset(
      AppIconPaths.userPath,
      width: width,
      height: height,
      colorFilter: colorFilter,
      excludeFromSemantics: true,
    );
  }

  static Widget shieldAnime({
    double? width,
    double? height,
    List<Widget>? children,
  }) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SvgPicture.asset(
          AppIconPaths.shieldAnimePath,
          width: width,
          height: height,
          excludeFromSemantics: true,
        ),
        if (children != null) ...children,
      ],
    );
  }

  static SvgPicture _svg(String path, double? width, double? height) =>
      SvgPicture.asset(
        path,
        width: width,
        height: height,
        excludeFromSemantics: true,
      );
}
