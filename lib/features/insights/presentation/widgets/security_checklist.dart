import 'package:defyx_vpn/features/insights/domain/security_check.dart';
import 'package:defyx_vpn/features/insights/presentation/widgets/insights_style.dart';
import 'package:defyx_vpn/features/settings/domain/country_names.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Each [SecurityCheck], ticked when [inputs] show it holds, then the
/// country sites see.
class SecurityChecklist extends StatelessWidget {
  const SecurityChecklist({super.key, required this.inputs});

  final SecurityInputs inputs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final passed = inputs.passed;
    final exit = inputs.isSecure ? inputs.knownExit : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final check in SecurityCheck.values)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: _CheckRow(
              text: _text(l10n, check),
              done: passed.contains(check),
            ),
          ),
        if (exit != null) ...[
          SizedBox(height: 6.h),
          Text(
            l10n.insightsAppearsFrom(_countryName(context, exit)),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: InsightsStyle.item(color: Colors.white70),
          ),
        ],
      ],
    );
  }

  String _countryName(BuildContext context, String code) =>
      CountryNames.of(code, Localizations.localeOf(context).languageCode) ??
      code.toUpperCase();

  String _text(AppLocalizations l10n, SecurityCheck check) => switch (check) {
    SecurityCheck.connectedToVpn => l10n.insightsCheckConnected,
    SecurityCheck.internetThroughVpn => l10n.insightsCheckInternet,
    SecurityCheck.locationHidden => l10n.insightsCheckLocation,
  };
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.text, required this.done});

  final String text;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final color = done ? Colors.white : Colors.white38;
    return Semantics(
      checked: done,
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_outline : Icons.radio_button_unchecked,
            size: 14.w,
            color: color,
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              text.toUpperCase(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: InsightsStyle.item(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
