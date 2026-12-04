import 'package:fitness_challenge/app/shell/app_tabs.dart';
import 'package:fitness_challenge/core/config/app_config.dart';
import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/features/account/presentation/account_screen.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fitness_challenge/features/device/presentation/pages/device_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/device_scan_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/heart_rate_page.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/pages/training_history_page.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/paywall_page.dart';
import 'package:fitness_challenge/features/profile/presentation/pages/onboarding_page.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/progression/presentation/pages/progression_page.dart';
import 'package:fitness_challenge/features/standards/presentation/pages/standards_page.dart';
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
  required AthleteProfileState Function() profileState,
  required bool Function() historyOpen,
  required bool Function() progressOpen,
  required bool Function() paywallOffered,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      if (state.matchedLocation == '/reset-password') {
        return null;
      }
      final bool blocked = updateState() is AppUpdateRequired;
      final bool onUpdate = state.matchedLocation == '/update-required';
      if (blocked) {
        return onUpdate ? null : '/update-required';
      }
      final AthleteProfileState profile = profileState();
      final bool onboarding = state.matchedLocation == '/onboarding';
      final bool editing =
          onboarding && state.uri.queryParameters['edit'] == '1';
      final bool needsOnboarding =
          profile is AthleteProfileLoading || profile is AthleteProfileNeeded;
      if (needsOnboarding) {
        return onboarding ? null : '/onboarding';
      }
      if (onUpdate || (onboarding && !editing)) {
        return '/';
      }
      if (!historyOpen() && state.matchedLocation.startsWith('/history')) {
        return '/';
      }
      if (!progressOpen() && state.matchedLocation.startsWith('/progression')) {
        return '/';
      }
      if (!paywallOffered() && state.matchedLocation == '/paywall') {
        return '/';
      }
      if (state.matchedLocation == '/settings/paywall' &&
          AppConfig.current.environment == AppEnvironment.prod) {
        return '/settings';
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
      GoRoute(
        path: '/reset-password',
        builder: (BuildContext context, GoRouterState state) {
          return ResetPasswordPage(
            token: state.uri.queryParameters['token'] ?? '',
          );
        },
      ),
      GoRoute(
        path: '/paywall',
        builder: (BuildContext context, GoRouterState state) {
          return PaywallPage(
            delayClose: state.uri.queryParameters['delay'] == '1',
          );
        },
      ),
      GoRoute(
        path: '/onboarding',
        builder: (BuildContext context, GoRouterState state) {
          return OnboardingPage(
            editing: state.uri.queryParameters['edit'] == '1',
          );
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
                path: '/progression',
                builder: (BuildContext context, GoRouterState state) {
                  return const ProgressionPage();
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/standards',
                builder: (BuildContext context, GoRouterState state) {
                  return const StandardsPage();
                },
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
                routes: <RouteBase>[
                  GoRoute(
                    path: 'paywall',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const PaywallPage();
                    },
                  ),
                  GoRoute(
                    path: 'account',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const AccountPage();
                    },
                  ),
                  GoRoute(
                    path: 'programs/:id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return ProgramPage(
                        productId: state.pathParameters['id']!,
                      );
                    },
                  ),
                  GoRoute(
                    path: 'sign-in',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const SignInPage();
                    },
                  ),
                  GoRoute(
                    path: 'register',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const RegisterPage();
                    },
                  ),
                  GoRoute(
                    path: 'forgot',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const ForgotPasswordPage();
                    },
                  ),
                  GoRoute(
                    path: 'unlock',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const UnlockPurchasePage();
                    },
                  ),
                  GoRoute(
                    path: 'code',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return VerificationCodePage(
                        email: state.uri.queryParameters['email'] ?? '',
                        purpose:
                            state.uri.queryParameters['purpose'] ?? 'login',
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
