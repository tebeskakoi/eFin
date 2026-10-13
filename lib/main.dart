import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/onboarding/data/onboarding_providers.dart';
import 'package:fintuck/features/onboarding/data/workspace_initializer.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:fintuck/features/workspaces/data/workspace_repository.dart';
import 'package:fintuck/firebase_options.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ru_RU', null);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final container = ProviderContainer();
  final l10n = lookupAppLocalizations(const Locale('ru'));

  WorkspaceInitializer.init(
    container.read(appStateDaoProvider),
    container.read(userRepositoryProvider),
    container.read(workspaceRepositoryProvider),
  );

  final onboardingError = await container
      .read(initializeAppUseCaseProvider)
      .call(
        initialFunds: [
          (name: l10n.fundSeedHousing, percent: 2500),
          (name: l10n.fundSeedProducts, percent: 2000),
          (name: l10n.fundSeedTransport, percent: 1000),
          (name: l10n.fundSeedEntertainment, percent: 1500),
          (name: l10n.fundSeedHealth, percent: 500),
          (name: l10n.fundSeedClothes, percent: 500),
          (name: l10n.fundSeedSavings, percent: 2000),
        ],
      );
  if (onboardingError != null) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: onboardingError,
        library: 'app_bootstrap',
        context: ErrorDescription('во время инициализации приложения'),
      ),
    );
  }

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Fintuck',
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
