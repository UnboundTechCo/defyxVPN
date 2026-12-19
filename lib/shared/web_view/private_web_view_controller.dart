import 'dart:io';

import 'package:defyx_vpn/core/tv/tv_keyboard_helper.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

/// A web view controller that runs JavaScript but keeps no cookies, has no
/// file or content access, no geolocation and no mixed content. [decide]
/// rules on every navigation; [onLoading] hears when a page starts and
/// finishes loading.
Future<WebViewController> createPrivateWebViewController({
  required NavigationDecision Function(NavigationRequest request) decide,
  required void Function(bool loading) onLoading,
}) async {
  // Use platform-specific params for native cookie blocking
  late final PlatformWebViewControllerCreationParams params;

  if (Platform.isIOS) {
    // iOS: Use WKWebView which blocks 3rd-party cookies by default (iOS 14+)
    params = WebKitWebViewControllerCreationParams(
      allowsInlineMediaPlayback: true,
      mediaTypesRequiringUserAction: const {},
    );
  } else if (Platform.isAndroid) {
    // Android: Use native WebView with built-in privacy features
    params = AndroidWebViewControllerCreationParams();
  } else {
    params = const PlatformWebViewControllerCreationParams();
  }

  final controller = WebViewController.fromPlatformCreationParams(params)
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (NavigationRequest request) {
          final decision = decide(request);
          if (decision == NavigationDecision.navigate) {
            // Clear cookies before every navigation to prevent tracking persistence
            WebViewCookieManager().clearCookies();
          }
          return decision;
        },
        onPageStarted: (String url) async {
          // Clear cookies when page starts loading as an additional safeguard
          await WebViewCookieManager().clearCookies();
          onLoading(true);
        },
        onPageFinished: (String url) => onLoading(false),
      ),
    )
    ..setUserAgent(
      'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 DNT/1',
    );

  if (controller.platform is AndroidWebViewController) {
    final android = controller.platform as AndroidWebViewController;
    await android.setAllowFileAccess(false);
    await android.setAllowContentAccess(false);
    await android.setGeolocationEnabled(false);
    await android.setMixedContentMode(MixedContentMode.neverAllow);
    final cookies = WebViewCookieManager().platform;
    if (cookies is AndroidWebViewCookieManager) {
      await cookies.setAcceptThirdPartyCookies(android, false);
    }
  }
  return controller;
}

/// Scrolls the page of [controller] by most of a screen for Up and Down
/// keys; other keys are left alone.
KeyEventResult scrollWebViewByKey(
  WebViewController? controller,
  KeyEvent event,
) {
  if (controller == null || event is KeyUpEvent) {
    return KeyEventResult.ignored;
  }
  final direction = TvKeyboardHelper.directionOf(event);
  if (direction != TraversalDirection.up &&
      direction != TraversalDirection.down) {
    return KeyEventResult.ignored;
  }
  final sign = direction == TraversalDirection.down ? 1 : -1;
  controller.runJavaScript(
    'window.scrollBy({top: $sign * window.innerHeight * 0.6, '
    'behavior: "smooth"});',
  );
  return KeyEventResult.handled;
}
