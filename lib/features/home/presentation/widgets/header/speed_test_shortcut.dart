import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';

void showWebViewBottomSheet(BuildContext context, String url) {
  final webViewController = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..loadRequest(Uri.parse(url));

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.95,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SpeedTest',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: AppTheme.fontFamily,
                      color: Colors.black,
                    ),
                  ),
                  IconButton(
                    tooltip: AppLocalizations.of(context).close,
                    icon: Icon(Icons.close),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
            Divider(height: 1),

            Expanded(child: WebViewWidget(controller: webViewController)),
          ],
        ),
      );
    },
  );
}
