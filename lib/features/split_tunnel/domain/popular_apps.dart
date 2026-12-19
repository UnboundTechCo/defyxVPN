import 'package:defyx_vpn/features/split_tunnel/domain/popular_apps_messaging.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/popular_apps_social.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/popular_apps_ai.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/popular_apps_streaming.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/popular_apps_more.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/popular_app.dart';

/// Every app the split tunnel offers, in the order it lists them.
const popularApps = <PopularApp>[
  ...messagingApps,
  ...socialApps,
  ...aiApps,
  ...streamingApps,
  ...moreApps,
];
