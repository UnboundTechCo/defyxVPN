import 'package:defyx_vpn/shared/widgets/defyx_headline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/connection_status_text.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/connection_state_widget.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/analyzing_status.dart';
import 'package:defyx_vpn/features/home/presentation/widgets/header/network_status_note.dart';
import 'package:defyx_vpn/features/home/application/home_ui_port.dart';

class HeaderSection extends ConsumerWidget {
  final VoidCallback onSecretTap;
  final VoidCallback? onPingRefresh;

  /// Whether the ad box under the header shows an ad.
  final bool adShowing;

  const HeaderSection({
    super.key,
    required this.onSecretTap,
    this.onPingRefresh,
    this.adShowing = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                GestureDetector(
                  onTap: onSecretTap,
                  child: const DefyxLogoText(),
                ),
                SizedBox(width: 6.w),
                Flexible(child: ConnectionStatusText()),
              ],
            ),
            ConnectionStateWidget(onPingRefresh: onPingRefresh),
            const NetworkStatusNote(),
            ref
                .read(homeUiPortProvider)
                .configFeedbackHost(adShowing: adShowing),
            SizedBox(height: 8.h),
            AnalyzingStatus(),
          ],
        ),
      ],
    );
  }
}
