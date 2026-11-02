import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/navigation/app_shell.dart';
import 'package:fintuck/features/funds/presentation/funds_screen.dart';
import 'package:fintuck/features/home/presentation/home_screen.dart';
import 'package:fintuck/features/onboarding/presentation/auth_onboarding_screen.dart';
import 'package:fintuck/features/onboarding/presentation/funds_onboarding_screen.dart';
import 'package:fintuck/features/profile/presentation/profile_screen.dart';
import 'package:fintuck/features/splash/presentation/splash_screen.dart';
import 'package:fintuck/features/transactions/presentation/transactions_screen.dart';
import 'package:fintuck/features/user/data/active_user_provider.dart';
import 'package:fintuck/features/user/presentation/user_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ValueNotifier<AsyncValue>(const AsyncLoading());
  ref.listen(activeUserProvider, (_, next) {
    refreshListenable.value = next;
  });
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoute.splash.path,
    refreshListenable: refreshListenable,

    redirect: (context, state) {
      final isGoingToOnboarding =
          state.matchedLocation == AppRoute.onboarding.path;
      final isGoingToSplash = state.matchedLocation == AppRoute.splash.path;

      final activeUserAsync = ref.read(activeUserProvider);
      if (activeUserAsync.isLoading) {
        return isGoingToSplash ? null : AppRoute.splash.path;
      }

      final user = activeUserAsync.value?.valueOrNull;

      if (user == null && !isGoingToOnboarding) return AppRoute.onboarding.path;
      if (user != null && isGoingToSplash) return AppRoute.home.path;

      return null;
    },

    routes: [
      GoRoute(
        path: AppRoute.splash.path,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoute.onboarding.path,
        builder: (_, _) => const AuthOnboardingScreen(),
      ),
      GoRoute(
        path: AppRoute.onboardingFunds.path,
        builder: (_, _) => const FundsOnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.home.path,
                builder: (_, _) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.transactions.path,
                builder: (_, _) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.funds.path,
                builder: (_, _) => const FundsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoute.profile.path,
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: AppRoute.userProfile.path.split('/').last,
                    builder: (_, _) => const UserProfileScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
