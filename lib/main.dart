// lib/main.dart
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/features/accounts/data/account_repository.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/user/data/user_repository.dart';
import 'package:efin/features/workspaces/data/workspace_repository.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/local/isar_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppInitializer {
  static Future<void> initialize(ProviderContainer container) async {
    await container.read(isarServiceProvider).init();

    final userRepo = container.read(userRepositoryProvider);
    final workspaceRepo = container.read(workspaceRepositoryProvider);
    final accountRepo = container.read(accountRepositoryProvider);
    final fundRepo = container.read(fundRepositoryProvider);
    if (await userRepo.getCurrentUser() == null) {
      await userRepo.create();
      await workspaceRepo.create();
      await accountRepo.create();
      await fundRepo.create(name: 'Жильё', percent: 2500);
      await fundRepo.create(name: 'Продукты', percent: 2000);
      await fundRepo.create(name: 'Транспорт', percent: 1000);
      await fundRepo.create(name: 'Развлечения', percent: 1500);
      await fundRepo.create(name: 'Здоровье', percent: 500);
      await fundRepo.create(name: 'Одежда', percent: 500);
      await fundRepo.create(name: 'Накопления', percent: 2000);
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [preferencesServiceProvider.overrideWithValue(PreferencesService(prefs))],
  );

  await AppInitializer.initialize(container);

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'eFin',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}