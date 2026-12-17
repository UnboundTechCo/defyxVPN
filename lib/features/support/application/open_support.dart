import 'package:defyx_vpn/shared/web_view/open_link.dart';

/// The ticket form on the market website: the way to support where the
/// Defyx Assistant chat is not offered (TV) or is switched off.
///
/// The support team gets an AI draft of the answer there, written with the
/// customer's orders, payments and tickets (market-backend
/// TicketDraftService). A visitor who is logged out logs in first and then
/// lands on the form again.
///
/// It opens in the browser, not the in-app web view: Google sign-in refuses
/// embedded web views. On TV, [openLink] falls back to the web view.
abstract final class SupportEntry {
  static const ticketUrl =
      'https://market.defyxvpn.com/customer/tickets/create';

  static Future<void> openForm({required String title}) =>
      openLink(ticketUrl, title: title);
}
