import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/app_dialog.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button.dart';
import 'package:defyx_vpn/shared/widgets/buttons/app_button_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// "Open a ticket?" with the choice to attach the app's logs (cleaned on the
/// device). Null when the user cancels, else whether to attach them.
/// [waits]: the ticket takes the question as it is, then the user waits for
/// the answer; else it opens a conversation. [sharesSettings]: says that the
/// app's settings go along.
Future<bool?> askTicketLogs(
  BuildContext context, {
  bool waits = false,
  bool sharesSettings = false,
}) => showDialog<bool>(
  context: context,
  builder: (_) => _TicketDialog(waits: waits, sharesSettings: sharesSettings),
);

class _TicketDialog extends StatefulWidget {
  const _TicketDialog({required this.waits, required this.sharesSettings});

  final bool waits;
  final bool sharesSettings;

  @override
  State<_TicketDialog> createState() => _TicketDialogState();
}

class _TicketDialogState extends State<_TicketDialog> {
  var _attachLogs = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    TextStyle text(double size, FontWeight weight) => TextStyle(
      fontSize: size,
      fontFamily: AppTheme.fontFamily,
      fontWeight: weight,
      color: Colors.black87,
      height: 1.5,
    );
    return AppDialog(
      key: const ValueKey('chat-ticket-dialog'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.assistantTicketTitle, style: text(17.sp, FontWeight.w600)),
          SizedBox(height: 8.h),
          Text(
            widget.waits
                ? l10n.supportFormTicketBody
                : l10n.assistantTicketBody,
            style: text(15.sp, FontWeight.w400),
          ),
          if (widget.sharesSettings) ...[
            SizedBox(height: 8.h),
            Text(
              l10n.assistantTicketSettings,
              key: const ValueKey('chat-ticket-settings'),
              style: text(
                13.sp,
                FontWeight.w400,
              ).copyWith(color: Colors.black54),
            ),
          ],
          SizedBox(height: 12.h),
          _CheckRow(
            label: l10n.assistantAttachLogs,
            style: text(13.sp, FontWeight.w400),
            value: _attachLogs,
            onChanged: (value) => setState(() => _attachLogs = value),
          ),
          SizedBox(height: 20.h),
          AppButton(
            key: const ValueKey('chat-ticket-confirm'),
            label: widget.waits
                ? l10n.supportFormTicketSend
                : l10n.assistantTicketConfirm,
            onPressed: () => Navigator.of(context).pop(_attachLogs),
          ),
          SizedBox(height: 8.h),
          AppButton(
            label: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(),
            variant: AppButtonVariant.secondary,
          ),
        ],
      ),
    );
  }
}

/// A label with its checkbox on the right in every language, as the app's
/// switches are; the label follows the locale.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.label,
    required this.style,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final TextStyle style;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(!value),
                child: Text(label, textDirection: textDirection, style: style),
              ),
            ),
            Checkbox(
              key: const ValueKey('chat-attach-logs'),
              value: value,
              onChanged: (checked) => onChanged(checked ?? false),
            ),
          ],
        ),
      ),
    );
  }
}
