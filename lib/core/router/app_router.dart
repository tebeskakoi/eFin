import 'package:efin/features/funds/screens/funds_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/funds',
  routes: [
    GoRoute(path: '/funds', builder: (context, state) => const FundsScreen()),
  ],
);
