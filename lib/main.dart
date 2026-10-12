import 'package:efin/data/local/database_providers.dart';
import 'package:efin/features/onboarding/data/onboarding_providers.dart';
import 'package:efin/features/user/data/user_repository.dart';
import 'package:efin/features/onboarding/data/workspace_initializer.dart';
import 'package:efin/features/workspaces/data/workspace_repository.dart';
import 'package:efin/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru_RU', null);

  final container = ProviderContainer();

  WorkspaceInitializer.init(
    container.read(appStateDaoProvider),
    container.read(userRepositoryProvider),
    container.read(workspaceRepositoryProvider),
  );

  final onboardingError = await container.read(initializeAppUseCaseProvider).call();
  if (onboardingError != null) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: onboardingError,
        library: 'app_bootstrap',
        context: ErrorDescription('во время инициализации приложения'),
      ),
    );
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'eFin',
      theme: AppTheme.light,
      routerConfig: appRouter,
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
