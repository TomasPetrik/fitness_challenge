import 'package:fitness_challenge/app/shell/app_tabs.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fitness_challenge/features/device/presentation/pages/device_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/device_scan_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/heart_rate_page.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/pages/training_history_page.dart';
import 'package:fitness_challenge/features/timer/presentation/pages/advanced_timer_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

GoRouter createAppRouter({
  required Listenable refresh,
  required AppUpdateState Function() updateState,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final blocked = updateState() is AppUpdateRequired;
      final onPage = state.matchedLocation == '/update-required';
      if (blocked) {
        return onPage ? null : '/update-required';
      }
      if (onPage) {
        return '/';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/update-required',
        builder: (BuildContext context, GoRouterState state) {
          return const UpdateRequiredPage();
        },
      ),
      StatefulShellRoute(
        builder:
            (
              BuildContext context,
              GoRouterState state,
              StatefulNavigationShell navigationShell,
            ) {
              return AppTabs(navigationShell: navigationShell);
            },
        navigatorContainerBuilder:
            (
              BuildContext context,
              StatefulNavigationShell navigationShell,
              List<Widget> children,
            ) {
              return IndexedStack(
                index: navigationShell.currentIndex,
                children: <Widget>[
                  for (var index = 0; index < children.length; index++)
                    TickerMode(
                      enabled: index == navigationShell.currentIndex,
                      child: children[index],
                    ),
                ],
              );
            },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (BuildContext context, GoRouterState state) {
                  return const DashboardPage();
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: 'heart-rate',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const HeartRatePage();
                    },
                    routes: <RouteBase>[
                      GoRoute(
                        path: 'devices',
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (BuildContext context, GoRouterState state) {
                          return const DeviceScanPage();
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'timer',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const AdvancedTimerPage();
                    },
                  ),
                  GoRoute(
                    path: 'training',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      final kind = state.extra;
                      return TrainingSessionPage(
                        kind: kind is TrainingKind ? kind : TrainingKind.gold,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/history',
                builder: (BuildContext context, GoRouterState state) {
                  return const TrainingHistoryPage();
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return TrainingHistoryDetailPage(
                        id: state.pathParameters['id']!,
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/settings',
                builder: (BuildContext context, GoRouterState state) {
                  return const DevicePage();
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
