import 'package:defyx_vpn/features/support/application/chat_view.dart';
import 'package:defyx_vpn/features/support/presentation/chat_actions.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_input_bar.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_banner.dart';
import 'package:defyx_vpn/features/support/presentation/widgets/chat_ticket_chip.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Under the open conversation, without the support form: a way to a person
/// (a ticket, or Premium without it) and the field to write in.
class ChatOpenFoot extends StatelessWidget {
  const ChatOpenFoot({
    super.key,
    required this.view,
    required this.offersTicket,
    required this.actions,
  });

  final ChatView view;
  final bool offersTicket;
  final ChatActions actions;

  @override
  Widget build(BuildContext context) {
    final ready = view.canSend && !view.acting;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (view.chat.ticket != null)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ChatTicketBanner(
              text: AppLocalizations.of(context).assistantTicketBanner,
            ),
          ),
        if (offersTicket)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ChatTicketChip(
                tickets: actions.tickets,
                enabled: ready,
                onTicket: () => actions.openTicket(null, waits: false),
                onGetPremium: actions.getPremium,
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
          child: ChatInputBar(canSend: ready, onSend: actions.send),
        ),
      ],
    );
  }
}
