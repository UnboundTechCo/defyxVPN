import 'package:defyx_vpn/shared/web_view/open_link.dart';

/// Where the Support button in the quick menu leads.
///
/// Today: the market website's new-ticket form. The support team gets an AI
/// draft of the answer there, written with the customer's orders, payments
/// and tickets (market-backend TicketDraftService). A visitor who is logged
/// out logs in first and then lands on the form again.
///
/// It opens in the browser, not the in-app web view: Google sign-in refuses
/// embedded web views. On TV, [openLink] falls back to the web view.
///
/// Later: the in-app support chat (docs/SUPPORT_CHAT_PLAN.md). Only this
/// function changes then; the button stays.
abstract final class SupportEntry {
  static const ticketUrl =
      'https://market.defyxvpn.com/customer/tickets/create';

  static Future<void> open({required String title}) =>
      openLink(ticketUrl, title: title);
}
