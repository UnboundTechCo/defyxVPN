import 'package:defyx_vpn/core/config/global_vars.dart';

/// Where to get the update for the build type the app was built as (its
/// store, TestFlight or GitHub).
String updateStoreUrl(String buildType) {
  switch (buildType) {
    case 'testFlight':
      return GlobalVars.testFlight;
    case 'appStore':
      return GlobalVars.appStore;
    case 'googlePlay':
      return GlobalVars.googlePlay;
    case 'github':
      return GlobalVars.github;
    case 'microsoftStore':
      return GlobalVars.microsoftStore;
    default:
      return GlobalVars.github;
  }
}
