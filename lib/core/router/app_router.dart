// lib/core/router/app_router.dart
import 'package:go_router/go_router.dart';
import '../../features/funds/screens/funds_screen.dart';
import 'package:flutter/material.dart';

// Создаем ключ для навигации, чтобы можно было обращаться к роутеру из любого места
final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/funds',
  routes: [
    GoRoute(
      path: '/funds',
      builder: (context, state) => const FundsScreen(),
    ),
  ],
);