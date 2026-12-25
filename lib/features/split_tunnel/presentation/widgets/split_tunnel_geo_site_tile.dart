import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_toggle_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// One country of the Country tab, styled as an app of the Apps tab: its
/// flag, its name and the switch that picks it.
class SplitTunnelGeoSiteTile extends StatelessWidget {
  final GeoSiteList list;
  final bool isSelected;
  final VoidCallback onToggle;

  const SplitTunnelGeoSiteTile({
    super.key,
    required this.list,
    required this.isSelected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return SplitTunnelToggleTile(
      leading: SizedBox.square(
        dimension: 30.r,
        child: Center(
          child: Text(list.flag, style: TextStyle(fontSize: 24.sp)),
        ),
      ),
      label: list.displayName,
      value: isSelected,
      onToggle: onToggle,
    );
  }
}
