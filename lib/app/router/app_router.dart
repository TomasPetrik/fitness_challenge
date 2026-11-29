import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/device_scan_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/heart_rate_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter() {
  return GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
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
    ],
  );
}
