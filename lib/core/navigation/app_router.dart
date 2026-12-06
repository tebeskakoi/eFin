import 'package:fintuck/core/enums/onboarding_step.dart';
import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/navigation/app_shell.dart';
import 'package:fintuck/features/accounts/data/accounts_list_provider.dart';
import 'package:fintuck/features/funds/presentation/funds_screen.dart';
import 'package:fintuck/features/home/presentation/home_screen.dart';
import 'package:fintuck/features/onboarding/presentation/account_onboarding_screen.dart';
import 'package:fintuck/features/onboarding/presentation/auth_onboarding_screen.dart';
import 'package:fintuck/features/onboarding/presentation/funds_onboarding_screen.dart';
import 'package:fintuck/features/profile/presentation/about_app_screen.dart';
import 'package:fintuck/features/profile/presentation/appearance_settings_screen.dart';
import 'package:fintuck/features/profile/presentation/profile_screen.dart';
import 'package:fintuck/features/profile/presentation/security_settings_screen.dart';
import 'package:fintuck/features/security/presentation/pin_setup_screen.dart';
import 'package:fintuck/features/splash/presentation/splash_screen.dart';
import 'package:fintuck/features/transactions/presentation/create_transaction_screen.dart';
import 'package:fintuck/features/transactions/presentation/transactions_screen.dart';
import 'package:fintuck/features/user/data/active_user_provider.dart';
import 'package:fintuck/features/user/domain/user_extensions.dart';
import 'package:fintuck/features/user/presentation/user_profile_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

String? _redirectTo(GoRouterState state, String targetPath) =>
    state.matchedLocation == targetPath ? null : targetPath;

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = ValueNotifier<AsyncValue>(const AsyncLoading());
  ref.listen(activeUserProvider, (_, next) {
    refreshListenable.value = next;
  });
  ref.listen(accountsListProvider, (_, next) {
    refreshListenable.value = next;
  });
  ref.onDispose(refreshListenable.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoute.splash.path,
    refreshListenable: refreshListenable,

    redirect: (context, state) {
      final activeUserAsync = ref.read(activeUserProvider);
      final accountsListAsync = ref.read(accountsListProvider);
      if (activeUserAsync.isLoading || accountsListAsync.isLoading) {
        return _redirectTo(state, AppRoute.splash.path);
      }

      final user = activeUserAsync.value?.valueOrNull;
      if (user == null) return _redirectTo(state, AppRoute.onboardingAuth.path);

      final accountsResult = accountsListAsync.value;
      if (accountsResult == null || accountsResult.isFailure) {
        return _redirectTo(state, AppRoute.splash.path);
      }
      final hasAccounts = accountsResult.valueOrNull!.isNotEmpty;

      if (!hasAccounts) {
        return _redirectTo(state, AppRoute.onboardingAccount.path);
      }

      final isFundsOnboardingDone = user.hasCompletedOnboarding(
        OnboardingStep.funds,
      );

      if (!isFundsOnboardingDone) {
        return _redirectTo(state, AppRoute.onboardingFunds.path);
      }

      return state.matchedLocation == AppRoute.splash.path
          ? AppRoute.home.path
          : null;
    },

    routes: [
      GoRoute(
        path: AppRoute.splash.path,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoute.onboardingAuth.path,
        builder: (_, _) => const AuthOnboardingScreen(),
      ),
      GoRoute(
        path: AppRoute.onboardingAccount.path,
        builder: (_, _) => const AccountOnboardingScreen(),
      ),
      GoRoute(
        path: AppRoute.onboardingFunds.path,
        builder: (_, state) {
          final isFromOnboarding = state.extra != 'help';
          return FundsOnboardingScreen(isFromOnboarding: isFromOnboarding);
        },
      ),
      GoRoute(
        path: AppRoute.createTransaction.path,
        pageBuilder: (context, state) => CupertinoPage(
          key: state.pageKey,
          child: const CreateTransactionScreen(),
        ),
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
                    pageBuilder: (context, state) => CupertinoPage(
                      key: state.pageKey,
                      child: ColoredBox(
                        color: context.colors.background,
                        child: const UserProfileScreen(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: AppRoute.appearance.path.split('/').last,
                    pageBuilder: (context, state) => CupertinoPage(
                      key: state.pageKey,
                      child: ColoredBox(
                        color: context.colors.background,
                        child: const AppearanceSettingsScreen(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: AppRoute.security.path.split('/').last,
                    pageBuilder: (context, state) => CupertinoPage(
                      key: state.pageKey,
                      child: ColoredBox(
                        color: context.colors.background,
                        child: const SecuritySettingsScreen(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: AppRoute.pinSetup.path.split('/').last,
                    pageBuilder: (context, state) => CupertinoPage(
                      key: state.pageKey,
                      child: ColoredBox(
                        color: context.colors.background,
                        child: const PinSetupScreen(),
                      ),
                    ),
                  ),
                  GoRoute(
                    path: AppRoute.aboutApp.path.split('/').last,
                    pageBuilder: (context, state) => CupertinoPage(
                      key: state.pageKey,
                      child: ColoredBox(
                        color: context.colors.background,
                        child: const AboutAppScreen(),
                      ),
                    ),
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
