import 'package:fitness_challenge/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fitness_challenge/features/device/presentation/pages/device_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/device_scan_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/heart_rate_page.dart';
import 'package:fitness_challenge/features/history/presentation/pages/training_history_page.dart';
import 'package:fitness_challenge/features/timer/presentation/pages/advanced_timer_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter() {
  return GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          return const DashboardPage();
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'heart-rate',
            builder: (BuildContext context, GoRouterState state) {
              return const HeartRatePage();
            },
            routes: <RouteBase>[
              GoRoute(
                path: 'devices',
                builder: (BuildContext context, GoRouterState state) {
                  return const DeviceScanPage();
                },
              ),
            ],
          ),
          GoRoute(
            path: 'timer',
            builder: (BuildContext context, GoRouterState state) {
              return const AdvancedTimerPage();
            },
          ),
          GoRoute(
            path: 'training',
            builder: (BuildContext context, GoRouterState state) {
              return const TrainingSessionPage();
            },
          ),
          GoRoute(
            path: 'device',
            builder: (BuildContext context, GoRouterState state) {
              return const DevicePage();
            },
          ),
          GoRoute(
            path: 'history',
            builder: (BuildContext context, GoRouterState state) {
              return const TrainingHistoryPage();
            },
            routes: <RouteBase>[
              GoRoute(
                path: ':id',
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
    ],
  );
}
