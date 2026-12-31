import 'package:defyx_vpn/core/theme/app_icon_paths.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Social network and brand icons (links in the menu and introduction).
abstract final class BrandIcons {
  static SvgPicture telegram({double? width, double? height}) =>
      _svg(AppIconPaths.telegramPath, width, height);

  static SvgPicture instagram({double? width, double? height}) =>
      _svg(AppIconPaths.instagramPath, width, height);

  static SvgPicture x({double? width, double? height}) =>
      _svg(AppIconPaths.xPath, width, height);

  static SvgPicture facebook({double? width, double? height}) =>
      _svg(AppIconPaths.facebookPath, width, height);

  static SvgPicture linkedin({double? width, double? height}) =>
      _svg(AppIconPaths.linkedinPath, width, height);

  static SvgPicture website({double? width, double? height}) =>
      _svg(AppIconPaths.websitePath, width, height);

  static SvgPicture telegramBot({double? width, double? height}) =>
      _svg(AppIconPaths.telegramBotPath, width, height);

  static SvgPicture youtube({double? width, double? height}) =>
      _svg(AppIconPaths.youtubePath, width, height);

  static SvgPicture _svg(String path, double? width, double? height) =>
      SvgPicture.asset(
        path,
        width: width,
        height: height,
        excludeFromSemantics: true,
      );
}
