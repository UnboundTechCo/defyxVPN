import 'package:defyx_vpn/core/theme/app_theme.dart';
import 'package:defyx_vpn/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:defyx_vpn/features/split_tunnel/domain/installed_app.dart';
import 'package:defyx_vpn/features/split_tunnel/application/split_tunnel_provider.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_list_card.dart';
import 'package:defyx_vpn/features/split_tunnel/presentation/widgets/split_tunnel_toggle_tile.dart';

const double _listMaxHeightFactor = 0.5;

class SplitTunnelInstalledAppsList extends ConsumerWidget {
  final String query;

  const SplitTunnelInstalledAppsList({super.key, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final installedApps = ref.watch(installedAppsProvider);
    final selected = ref.watch(splitTunnelProvider.select((c) => c.apps));
    final notifier = ref.read(splitTunnelProvider.notifier);

    return installedApps.when(
      loading: () => const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, _) => const _EmptyMessage(),
      data: (apps) {
        final needle = query.trim().toLowerCase();
        final visibleApps = needle.isEmpty
            ? apps
            : apps
                  .where(
                    (a) =>
                        a.name.toLowerCase().contains(needle) ||
                        a.packageName.toLowerCase().contains(needle),
                  )
                  .toList();

        if (visibleApps.isEmpty) return const _EmptyMessage();

        return SplitTunnelListCard(
          maxHeight: _listMaxHeightFactor.sh,
          itemCount: visibleApps.length,
          itemBuilder: (context, index) {
            final app = visibleApps[index];
            return SplitTunnelToggleTile(
              key: ValueKey(app.packageName),
              leading: _AppIcon(app: app),
              label: app.name,
              value: selected.contains(app.packageName),
              onToggle: () => notifier.toggleApp(app.packageName),
            );
          },
        );
      },
    );
  }
}

class _AppIcon extends ConsumerWidget {
  final InstalledApp app;

  const _AppIcon({required this.app});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = 30.r;
    final svg = app.iconSvg;
    final icon =
        app.icon ??
        (svg == null
            ? ref.watch(appIconProvider(app.packageName)).valueOrNull
            : null);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8.r),
      child: icon != null
          ? Image.memory(
              icon,
              width: size,
              height: size,
              cacheWidth: 96,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            )
          : svg != null
          ? SvgPicture.memory(
              svg,
              width: size,
              height: size,
              excludeFromSemantics: true,
            )
          : Icon(Icons.apps, size: size, color: Colors.grey[400]),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage();

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 32.h),
        child: Center(
          child: Text(
            AppLocalizations.of(context).splitTunnelNoApps,
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: AppTheme.fontFamily,
              color: Colors.grey[400],
            ),
          ),
        ),
      ),
    );
  }
}
