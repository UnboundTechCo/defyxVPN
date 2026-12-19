import 'dart:io';
import 'package:defyx_vpn/core/logging/app_log.dart';
import 'package:defyx_vpn/core/theme/app_colors.dart';
import 'package:defyx_vpn/core/tv/tv_support.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:defyx_vpn/shared/web_view/private_web_view_controller.dart';
import 'package:defyx_vpn/shared/web_view/web_view_chrome.dart';
import 'package:defyx_vpn/shared/web_view/web_view_policy.dart';

/// Shows one of the app's own web pages inside the app.
///
/// The view only stays on https pages of [allowedHosts] (and their
/// subdomains), which default to the host of [url] and the company's sites. A link anywhere else opens
/// in the browser instead, and schemes such as intent:, file: or javascript:
/// are refused. Pages run JavaScript but get no bridge to the app, no file or
/// content access, no mixed content and no third-party cookies.
class CustomWebViewScreen extends StatefulWidget {
  final String url;
  final String title;
  final Set<String>? allowedHosts;

  const CustomWebViewScreen({
    super.key,
    required this.url,
    required this.title,
    this.allowedHosts,
  });

  @override
  State<CustomWebViewScreen> createState() => _CustomWebViewScreenState();
}

class _CustomWebViewScreenState extends State<CustomWebViewScreen> {
  WebViewController? _controller;
  bool _isLoading = true;

  late final Set<String> _allowedHosts = {
    for (final host in widget.allowedHosts ?? webViewDefaultHosts(widget.url))
      if (host.isNotEmpty) host.toLowerCase(),
  };

  bool _isAllowed(Uri uri) => webViewAllows(uri, _allowedHosts);
  NavigationDecision _decide(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    if (uri == null) return NavigationDecision.prevent;
    switch (webViewNavigation(
      uri,
      isMainFrame: request.isMainFrame,
      hosts: _allowedHosts,
    )) {
      case WebViewNavigation.stay:
        return NavigationDecision.navigate;
      case WebViewNavigation.openOutside:
        _openOutside(uri);
      case WebViewNavigation.refuse:
        AppLog.debug('Web view refused ${uri.scheme}: navigation');
    }
    return NavigationDecision.prevent;
  }

  Future<void> _openOutside(Uri uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      AppLog.error('Could not open $uri outside the app: $e');
    }
  }

  @override
  void initState() {
    super.initState();

    if (!(Platform.isAndroid || Platform.isIOS)) {
      _openInBrowser();
      return;
    }

    _initializeWebView();
  }

  Future<void> _initializeWebView() async {
    // Clear all cookies before loading to prevent tracking
    await WebViewCookieManager().clearCookies();
    final controller = await createPrivateWebViewController(
      decide: _decide,
      onLoading: (loading) {
        if (mounted) setState(() => _isLoading = loading);
      },
    );

    // Only the page's own host is ever loaded directly.
    final start = Uri.tryParse(widget.url);
    if (start == null || !_isAllowed(start)) {
      AppLog.debug('Web view refused to open ${widget.url}');
      if (start != null && webViewExternalSchemes.contains(start.scheme)) {
        await _openOutside(start);
      }
      if (mounted) Navigator.of(context).pop();
      return;
    }
    await controller.loadRequest(start);

    _controller = controller;

    if (mounted) {
      setState(() {});
    }

    AppLog.debug(
      'WebView initialized: Native privacy + continuous cookie blocking',
    );
  }

  Future<void> _openInBrowser() async {
    final uri = Uri.parse(widget.url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          AppLog.error('Could not launch URL: ${widget.url}');
        }
      }
    } catch (e) {
      if (mounted) {
        AppLog.error('Error launching URL: $e');
      }
    } finally {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // For desktop platforms, show loading while opening browser
    if (!(Platform.isAndroid || Platform.isIOS)) {
      return Scaffold(
        backgroundColor: Colors.white,
        appBar: webViewAppBar(context, widget.title),
        body: const OpeningInBrowserBody(),
      );
    }

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleScrollKeys,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: webViewAppBar(
          context,
          widget.title,
          autofocusClose: TvSupport.isTv,
        ),
        body: SafeArea(
          top: false,
          child: Stack(
            children: [
              if (_controller != null)
                // On TV the web view is not a D-pad focus stop (it would trap
                // focus); Up/Down scroll it instead, see _handleScrollKeys.
                ExcludeFocus(
                  excluding: TvSupport.isTv,
                  child: WebViewWidget(controller: _controller!),
                )
              else
                const SizedBox.shrink(),
              if (_isLoading)
                Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Scrolls the page with Up/Down while D-pad focus stays on Close.
  KeyEventResult _handleScrollKeys(FocusNode node, KeyEvent event) =>
      scrollWebViewByKey(_controller, event);
}
