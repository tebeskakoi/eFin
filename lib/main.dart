import 'dart:nativewrappers/_internal/vm/lib/ffi_allocation_patch.dart';

import 'package:efin/data/local/database_providers.dart';
import 'package:efin/data/local/preferences/preferences_service.dart';
import 'package:efin/features/onboarding/di/onboarding_providers.dart';
import 'package:efin/features/user/data/user_repository.dart';
import 'package:efin/features/workspaces/data/workspace_initializer.dart';
import 'package:efin/features/workspaces/data/workspace_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru_RU', null);

  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: [
      preferencesServiceProvider.overrideWithValue(PreferencesService(prefs)),
    ],
  );

  WorkspaceInitializer.init(
    await container.read(appStateDaoProvider),
    await container.read(userRepositoryProvider),
    await container.read(workspaceRepositoryProvider),
  );
  final onboardingError = await container.read(initializeAppUseCaseProvider)();
  if (onboardingError != null) {
    debugPrint('Onboarding failed: $onboardingError');
  }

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
