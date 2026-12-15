/// The company's own sites. defyxvpn.com redirects its privacy policy and
/// terms to unboundtech.de, so both are always allowed.
const _firstPartyHosts = {'defyxvpn.com', 'unboundtech.de'};

/// The hosts a web view started at [url] may show: its own host and the
/// company's sites.
Set<String> webViewDefaultHosts(String url) => {
  ..._firstPartyHosts,
  if ((Uri.tryParse(url)?.host ?? '').isNotEmpty)
    Uri.parse(url).host.toLowerCase(),
};

/// Whether the in-app web view may show [uri]: https on one of [hosts] or
/// their subdomains. [hosts] are lower case.
bool webViewAllows(Uri uri, Set<String> hosts) {
  if (uri.scheme != 'https') return false;
  final host = uri.host.toLowerCase();
  return hosts.any((allowed) => host == allowed || host.endsWith('.$allowed'));
}

/// Link schemes that may leave the app, to the browser or mail app.
const webViewExternalSchemes = {'https', 'http', 'mailto', 'tel'};

/// What the web view does with a link.
enum WebViewNavigation {
  /// Show it in the web view.
  stay,

  /// Open it in the browser or another app.
  openOutside,

  /// Ignore it.
  refuse,
}

/// What the web view does with a link to [uri] allowed to show [hosts]:
/// allowed pages stay; frames inside them may load other https sites (such
/// as a payment form) but cannot take over the screen; other web, mail and
/// phone links open outside; anything else is refused.
WebViewNavigation webViewNavigation(
  Uri uri, {
  required bool isMainFrame,
  required Set<String> hosts,
}) {
  if (webViewAllows(uri, hosts)) return WebViewNavigation.stay;
  if (!isMainFrame && uri.scheme == 'https') return WebViewNavigation.stay;
  if (isMainFrame && webViewExternalSchemes.contains(uri.scheme)) {
    return WebViewNavigation.openOutside;
  }
  return WebViewNavigation.refuse;
}
