# Refactoring progress

What each phase of [`REFACTORING_PLAN.md`](REFACTORING_PLAN.md) changed, and where it departs from the plan. The numbers are compared with [`baseline.md`](baseline.md).

## Phase 1: folder moves

197 files moved to the feature-first layout with `tool/refactor/migrate_imports.dart` (reads [`move_map.tsv`](move_map.tsv)); every import is a `package:` import. Workflows, scripts, native comments and docs point at the new paths.

Correction made in Phase 2: the move had also rewritten the imports of the generated `lib/l10n/app_localizations*.dart`. `flutter gen-l10n` writes them back on every build, so they are committed as generated again and the tool skips them.

## Phase 2: dependency direction

`tool/check_layers.dart` checks the rules of plan §3.1 and runs in CI. It found 65 violations; there are none now.

| Problem | Fix |
|---|---|
| Features imported `app/router` for route names | `core/navigation/app_routes.dart` holds `DefyxVPNRoutes`, `rootNavigatorKey` and `currentRouteProvider`; `app/` overrides the provider with the router's location |
| `vpn.dart` → router, Private DNS dialog | `VpnUiPort` (vpn/application), implemented by `AppVpnUi` in `app/ports`. The notice itself is `PrivateDnsNotice` |
| core → features: `CrashContext`, `UsageCount.attach`, `AppIntegrity`, `AppApiResponse`, `open_link` | `CrashContext` and `UsageCountTrigger` in `app/bootstrap`; `AppIntegrity.check` gets the certificate lookup from `main.dart`; `AppApiResponse` next to `Hint` in home/data; `open_link` and the web view in `shared/web_view` |
| vpn/data held app wiring: quick-settings tile, desktop tray handler | `app/shell/vpn_tile.dart`, `app/shell/desktop/`; the providers features read stay in vpn/application |
| `MainScreenBackground` (shared) used `ConnectionStatus` | It takes a `BackgroundTone`; `ConnectionStatus.backgroundTone` maps onto it |
| `DefyxNavBar.coveredHeight` used by Home and Settings | `shared/layout/nav_bar_metrics.dart` |
| Six features called `VpnBridge`/`NetworkStatus` in vpn/data | One narrow port per need in `vpn/domain/vpn_ports.dart`, handed out by `VpnPorts` (vpn/application) over `VpnBridgePorts` |
| `FlowlineService` in data/ read application providers | Moved to connection_methods/application; its interface and `FlowlineSettings` to domain/ |
| Connection-method UI spread over three folders in an import cycle | All under `settings/presentation/widgets/{connection_methods,marketplace}`; `QuickMenuItem` to `shared/widgets` |
| Home built the ad box, update dialog and logs overlay; Settings opened the logs | `HomeUiPort`, `SettingsUiPort`, implemented by `AppFeatureUi` in `app/ports` |
| Layer slips inside features | `SettingsText` to application, `plans_price` to data, `speed_measurement_config` to domain, `register` to application, `SubscriptionUsageResponse` to premium/domain |

Constructor injection (step 3) was done for `NetworkStatus`, `BandwidthMeasurementService` and `SecretTapHandler`, with new tests. The allowlisted services (`VPN`, the ad strategies, `SpeedTestNotifier`, `BalancePurchaseService`, `AlertService`) get it in their Phase 5 splits, because the allowlist doesn't let them grow.

Departures from the plan:

- `open_link` is in `shared/web_view`, not `core/utils`: it opens the in-app web view, a widget.
- The main-screen golden test adds `appFeatureUiOverrides` to its `ProviderScope`, as `main.dart` does. Its images did not change.
- Two allowlist entries (`vpn.dart`, `settings_provider.dart`) were lowered after small extractions made to keep them from growing; `defyx_navbar.dart` left the allowlist.

Gates at the end of Phase 2: 63 analyzer issues (baseline 63), 384 tests passing, file-length check passing (65 entries), no layer violations, `flutter build bundle` compiles.
