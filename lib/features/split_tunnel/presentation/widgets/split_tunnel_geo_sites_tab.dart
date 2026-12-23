import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/features/split_tunnel/application/geo_site_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/geo_site_list.dart';
import 'package:defyx_vpn/features/split_tunnel/domain/split_tunnel_config.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_geo_site_tile.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_list_card.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:defyx_vpn/shared/widgets/tv_focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const double _listMaxHeightFactor = 0.5;
const Color _accentColor = Color(0xFFFFC927);

/// The Country tab: the countries the backend lists, one of which the user
/// may pick so its sites skip the tunnel.
class SplitTunnelGeoSitesTab extends ConsumerWidget {
  final String query;

  const SplitTunnelGeoSitesTab({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lists = ref.watch(geoSiteListsProvider);
    final excludes = ref.watch(
      splitTunnelProvider.select(
        (c) => c.mode == SplitTunnelMode.excludeSelected,
      ),
    );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _Note(l10n.splitTunnelGeoSitesNote)),
        if (!excludes)
          SliverToBoxAdapter(
            child: _Note(
              l10n.splitTunnelGeoSitesExcludeOnly,
              color: _accentColor,
            ),
          ),
        lists.when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, _) => SliverToBoxAdapter(
            child: _LoadFailed(
              onRetry: () => ref.invalidate(geoSiteListsProvider),
            ),
          ),
          data: (lists) => _GeoSiteList(
            lists: lists.where((list) => list.matches(query)).toList(),
          ),
        ),
      ],
    );
  }
}

class _GeoSiteList extends ConsumerWidget {
  final List<GeoSiteList> lists;

  const _GeoSiteList({required this.lists});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final picked = ref.watch(splitTunnelProvider.select((c) => c.geoSite));
    final notifier = ref.read(splitTunnelProvider.notifier);
    if (lists.isEmpty) {
      return SliverToBoxAdapter(
        child: _Note(
          AppLocalizations.of(context).splitTunnelGeoSitesEmpty,
          center: true,
        ),
      );
    }

    return SplitTunnelListCard(
      maxHeight: _listMaxHeightFactor.sh,
      itemCount: lists.length,
      itemBuilder: (context, index) {
        final list = lists[index];
        final isSelected = list.countryCode == picked;
        return SplitTunnelGeoSiteTile(
          key: ValueKey(list.countryCode),
          list: list,
          isSelected: isSelected,
          onToggle: () =>
              notifier.setGeoSite(isSelected ? null : list.countryCode),
        );
      },
    );
  }
}

class _LoadFailed extends StatelessWidget {
  final VoidCallback onRetry;

  const _LoadFailed({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _Note(l10n.splitTunnelGeoSitesLoadFailed, center: true),
        TvFocusRing(
          borderRadius: BorderRadius.circular(100.r),
          child: TextButton(
            onPressed: onRetry,
            child: Text(
              l10n.splitTunnelGeoSitesRetry,
              style: TextStyle(
                fontSize: 15.sp,
                fontFamily: AppTheme.fontFamily,
                color: _accentColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  final Color? color;
  final bool center;

  const _Note(this.text, {this.color, this.center = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: center
          ? EdgeInsets.symmetric(vertical: 24.h, horizontal: 14.w)
          : EdgeInsets.only(bottom: 12.h, left: 14.w, right: 14.w),
      child: Text(
        text,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: TextStyle(
          fontSize: 13.sp,
          fontFamily: AppTheme.fontFamily,
          fontWeight: FontWeight.w400,
          color: color ?? Colors.grey[400],
        ),
      ),
    );
  }
}
