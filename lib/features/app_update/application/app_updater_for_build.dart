import 'dart:io';

import 'package:defyx_vpn/core/config/global_vars.dart';
import 'package:defyx_vpn/features/app_update/application/app_updater.dart';
import 'package:defyx_vpn/features/app_update/data/play_in_app_update_gateway.dart';
import 'package:defyx_vpn/features/app_update/domain/update_store_url.dart';
import 'package:url_launcher/url_launcher.dart';

/// The updater for the store this build was made for: Google Play builds
/// update in the app, every other build opens its store or download page.
AppUpdater appUpdaterForThisBuild() {
  final buildType = GlobalVars.appBuildType;
  return AppUpdater(
    inApp: Platform.isAndroid && buildType == 'googlePlay'
        ? PlayInAppUpdateGateway()
        : null,
    openStorePage: () => _openPage(updateStoreUrl(buildType)),
  );
}

Future<void> _openPage(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}
