import 'package:efin/features/funds/screens/funds_screen.dart';
import 'package:efin/features/home/screens/home_screen.dart';
import 'package:efin/features/transactions/screens/transactions_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/transactions', builder: (context, state) => const TransactionsScreen()),
    GoRoute(path: '/funds', builder: (context, state) => const FundsScreen()),
  ],
);
