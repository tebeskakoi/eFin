import 'package:efin/core/router/app_route.dart';
import 'package:efin/features/funds/screens/funds_screen.dart';
import 'package:efin/features/home/screens/home_screen.dart';
import 'package:efin/features/transactions/screens/transactions_screen.dart';
import 'package:efin/core/navigation/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoute.home.path,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell)
          => AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoute.home.path,
            builder: (_, _) => const HomeScreen()
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoute.transactions.path,
            builder: (_, _) => const TransactionsScreen()
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: AppRoute.funds.path,
            builder: (_, _) => const FundsScreen()
          ),
        ]),
      ],
    ),
  ],
);
