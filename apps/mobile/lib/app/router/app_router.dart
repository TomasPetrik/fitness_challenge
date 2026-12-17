import 'package:fitness_challenge/app/shell/app_tabs.dart';
import 'package:fitness_challenge/app/widgets/launch_splash.dart';
import 'package:fitness_challenge/features/account/presentation/account_pages.dart';
import 'package:fitness_challenge/features/account/presentation/account_screen.dart';
import 'package:fitness_challenge/features/account/presentation/program_plan_page.dart';
import 'package:fitness_challenge/features/app_update/presentation/app_update_controller.dart';
import 'package:fitness_challenge/features/app_update/presentation/update_prompt.dart';
import 'package:fitness_challenge/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fitness_challenge/core/debug/api_call_log.dart';
import 'package:fitness_challenge/features/debug/presentation/api_call_log_entry_detail_page.dart';
import 'package:fitness_challenge/features/debug/presentation/api_call_log_page.dart';
import 'package:fitness_challenge/features/device/presentation/pages/device_page.dart';
import 'package:fitness_challenge/features/entry/domain/entry_gate.dart';
import 'package:fitness_challenge/features/entry/presentation/sync_pages.dart';
import 'package:fitness_challenge/features/entry/presentation/welcome_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/device_scan_page.dart';
import 'package:fitness_challenge/features/heart_rate_monitor/presentation/pages/heart_rate_page.dart';
import 'package:fitness_challenge/features/history/domain/training_kind.dart';
import 'package:fitness_challenge/features/history/presentation/pages/training_history_page.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/my_plans_page.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/paywall_page.dart';
import 'package:fitness_challenge/features/profile/presentation/pages/onboarding_page.dart';
import 'package:fitness_challenge/features/profile/presentation/state/athlete_profile_controller.dart';
import 'package:fitness_challenge/features/progression/presentation/pages/progression_page.dart';
import 'package:fitness_challenge/features/premium/presentation/pages/exercises_tab_page.dart';
import 'package:fitness_challenge/features/standards/presentation/pages/standards_reference_page.dart';
import 'package:fitness_challenge/features/timer/presentation/pages/advanced_timer_page.dart';
import 'package:fitness_challenge/features/training_session/presentation/pages/training_session_page.dart';
import 'package:fitness_challenge/features/premium/pending_store_purchase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

bool _isPaywallLocation(String location) {
  return location == '/paywall' || location == '/settings/paywall';
}

bool _isPaywallSignInRoute(String location) {
  return location == '/welcome' || location.startsWith('/welcome/');
}

bool _isPaywallWebUnlockRoute(String location) {
  return location == '/settings/unlock' || location == '/settings/code';
}

bool _isPaywallCheckout(BuildContext context, GoRouterState state) {
  if (state.uri.queryParameters.containsKey('resumePurchase')) {
    return true;
  }
  try {
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    if (container.read(paywallCheckoutActiveProvider)) {
      return true;
    }
    return container.read(pendingStorePurchaseProvider) != null;
  } on Object {
    return false;
  }
}

String? _paywallCheckoutRedirect(BuildContext context, String location) {
  try {
    final ProviderContainer container = ProviderScope.containerOf(
      context,
      listen: false,
    );
    if (!container.read(paywallCheckoutActiveProvider)) {
      return null;
    }
    final PendingStorePurchase? pending = container
        .read(pendingStorePurchaseProvider);
    if (pending == null) {
      return null;
    }
    if (_isPaywallLocation(location) ||
        _isPaywallSignInRoute(location) ||
        _isPaywallWebUnlockRoute(location)) {
      return null;
    }
    return paywallResumeUri(pending);
  } on Object {
    return null;
  }
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(
  debugLabel: 'root',
);

GoRouter createAppRouter({
  required Listenable refresh,
  required AppUpdateState Function() updateState,
  required AthleteProfileState Function() profileState,
  required EntryDestination Function() entry,
  required bool Function() historyOpen,
  required bool Function() progressOpen,
}) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      if (state.matchedLocation == '/reset-password' ||
          state.matchedLocation == '/continue') {
        return null;
      }
      final bool blocked = updateState() is AppUpdateRequired;
      final bool onUpdate = state.matchedLocation == '/update-required';
      if (blocked) {
        return onUpdate ? null : '/update-required';
      }
      final String location = state.matchedLocation;
      final String? checkoutPaywall = _paywallCheckoutRedirect(context, location);
      if (checkoutPaywall != null) {
        return checkoutPaywall;
      }
      if (_isPaywallLocation(location) && _isPaywallCheckout(context, state)) {
        return null;
      }
      final bool emailFlow =
          location == '/welcome/email' || location == '/welcome/code';
      switch (entry()) {
        case EntryDestination.boot:
          if (location == '/start') {
            return null;
          }
          return '/start';
        case EntryDestination.signingIn:
          return null;
        case EntryDestination.welcome:
          if (location == '/welcome' || location.startsWith('/welcome/')) {
            return null;
          }
          return '/welcome';
        case EntryDestination.profileChoice:
          return location == '/sync/profile' ? null : '/sync/profile';
        case EntryDestination.historyChoice:
          return location == '/sync/history' ? null : '/sync/history';
        case EntryDestination.retry:
          return location == '/sync/retry' ? null : '/sync/retry';
        case EntryDestination.onboarding:
        case EntryDestination.home:
          if (emailFlow) {
            return null;
          }
          if (location == '/start' ||
              location == '/welcome' ||
              location.startsWith('/sync/')) {
            if (entry() == EntryDestination.onboarding) {
              return '/onboarding';
            }
            return '/';
          }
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
        path: '/debug/api-log',
        parentNavigatorKey: rootNavigatorKey,
        builder: (BuildContext context, GoRouterState state) {
          return const ApiCallLogPage();
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'detail',
            parentNavigatorKey: rootNavigatorKey,
            builder: (BuildContext context, GoRouterState state) {
              final Object? extra = state.extra;
              if (extra is! ApiCallRecord) {
                return const ApiCallLogPage();
              }
              return ApiCallLogEntryDetailPage(entry: extra);
            },
          ),
        ],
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
        path: '/continue',
        redirect: (BuildContext context, GoRouterState state) => '/',
      ),
      GoRoute(
        path: '/paywall',
        builder: (BuildContext context, GoRouterState state) {
          return PaywallPage(
            delayClose:
                state.uri.queryParameters['delay'] == '1' &&
                !state.uri.queryParameters.containsKey('resumePurchase'),
            resumePurchaseProductId:
                state.uri.queryParameters['resumePurchase'],
          );
        },
      ),
      GoRoute(
        path: '/start',
        builder: (BuildContext context, GoRouterState state) {
          return const LaunchSplash();
        },
      ),
      GoRoute(
        path: '/welcome',
        builder: (BuildContext context, GoRouterState state) {
          return const WelcomePage();
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'email',
            builder: (BuildContext context, GoRouterState state) {
              return const EmailContinuePage();
            },
          ),
          GoRoute(
            path: 'code',
            builder: (BuildContext context, GoRouterState state) {
              return VerificationCodePage(
                email: state.uri.queryParameters['email'] ?? '',
                purpose: 'login',
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: '/sync/profile',
        builder: (BuildContext context, GoRouterState state) {
          return const ProfileChoicePage();
        },
      ),
      GoRoute(
        path: '/sync/history',
        builder: (BuildContext context, GoRouterState state) {
          return const HistoryChoicePage();
        },
      ),
      GoRoute(
        path: '/sync/retry',
        builder: (BuildContext context, GoRouterState state) {
          return const SyncRetryPage();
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
                    path: 'training/:kind',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return TrainingSessionPage(
                        key: state.pageKey,
                        kind: TrainingKindLabel.fromSessionRoute(
                          extra: state.extra,
                          pathKind: state.pathParameters['kind'],
                        ),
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
                  return const ExercisesTabPage();
                },
                routes: <RouteBase>[
                  GoRoute(
                    path: 'reference',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const StandardsReferencePage();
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
                routes: <RouteBase>[
                  GoRoute(
                    path: 'plans',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return const MyPlansPage();
                    },
                  ),
                  GoRoute(
                    path: 'paywall',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (BuildContext context, GoRouterState state) {
                      return PaywallPage(
                        resumePurchaseProductId:
                            state.uri.queryParameters['resumePurchase'],
                      );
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
                      return ProgramPlanPage(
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
