import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/features/accounts/data/account_repository.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/user/data/user_repository.dart';
import 'package:efin/features/workspaces/data/workspace_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/local/isar_service.dart';

/// Initializes persistent dependencies and the first local workspace.
class AppInitializer {
  static Future<void> initialize(ProviderContainer container) async {
    await container.read(isarServiceProvider).init();

    final userRepository = container.read(userRepositoryProvider);
    if (await userRepository.getCurrentUser() != null) return;

    await _createInitialData(container, userRepository);
  }

  static Future<void> _createInitialData(
    ProviderContainer container,
    UserRepository userRepository,
  ) async {
    final workspaceRepository = container.read(workspaceRepositoryProvider);
    final accountRepository = container.read(accountRepositoryProvider);
    final fundRepository = container.read(fundRepositoryProvider);

    await userRepository.create();
    await workspaceRepository.create();
    await accountRepository.create();

    for (final seed in _initialFundSeeds) {
      await fundRepository.create(name: seed.name, percent: seed.percent);
    }
  }
}

const _initialFundSeeds = <_FundSeed>[
  _FundSeed('Жильё', 2500),
  _FundSeed('Продукты', 2000),
  _FundSeed('Транспорт', 1000),
  _FundSeed('Развлечения', 1500),
  _FundSeed('Здоровье', 500),
  _FundSeed('Одежда', 500),
  _FundSeed('Накопления', 2000),
];

class _FundSeed {
  const _FundSeed(this.name, this.percent);

  final String name;
  final int percent;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru_RU', null);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      preferencesServiceProvider.overrideWithValue(PreferencesService(prefs)),
    ],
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
