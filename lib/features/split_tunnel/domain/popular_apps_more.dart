import 'package:defyx_vpn/features/split_tunnel/domain/popular_app.dart';

/// Music, stores, tools and wallets, in the order the app lists them.
const moreApps = <PopularApp>[
  PopularApp(
    id: 'deezer',
    name: 'Deezer',
    domains: ['deezer.com', 'dzcdn.net'],
  ),
  PopularApp(
    id: 'appstore',
    name: 'App Store',
    domains: [
      'amp-api-edge.apps.apple.com',
      'amp-api-search-edge.apps.apple.com',
      'amp-api.apps.apple.com',
      'api-edge.apps.apple.com',
      'iosapps.itunes.g.aaplimg.com',
      'itun.es',
      'itunes-apple.com.akadns.net',
      'itunes.apple.com',
      'itunes.com',
      'mzstatic.com',
      'osxapps.itunes.g.aaplimg.com',
    ],
  ),
  PopularApp(
    id: 'trello',
    name: 'Trello',
    domains: ['atl-paas.net', 'atlassian.com', 'trello.com', 'trellocdn.com'],
  ),
  PopularApp(
    id: 'trustwallet',
    name: 'Trust Wallet',
    domains: ['trustwallet.com'],
  ),
];
