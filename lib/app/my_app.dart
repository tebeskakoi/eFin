import 'package:fintuck/core/navigation/app_router.dart';
import 'package:fintuck/core/theme/app_theme.dart';
import 'package:fintuck/core/theme/theme_mode_provider.dart';
import 'package:fintuck/features/security/data/app_lock_notifier.dart';
import 'package:fintuck/features/security/presentation/pin_lock_screen.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider).value ?? ThemeMode.system;

    return MaterialApp.router(
      title: 'Fintuck',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      builder: (_, child) {
        return Consumer(
          builder: (_, ref, _) {
            final lockState = ref.watch(appLockProvider).value;
            final isLocked =
                lockState != null && lockState.hasPin && lockState.isLocked;

            return Stack(
              children: [
                child ?? const SizedBox.shrink(),
                if (isLocked)
                  Navigator(
                    onGenerateRoute: (_) => MaterialPageRoute(
                      builder: (_) => const PinLockScreen(),
                    ),
                  ),
              ],
            );
          },
        );
      },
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
