import 'dart:ui';

import 'package:fintuck/core/constants/app_info.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/security/data/security_lifecycle_provider.dart';
import 'package:fintuck/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

Future<ProviderContainer> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('ru_RU', '');

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseCrashlytics.instance.setCustomKey('app_version', AppInfo.version);
  FirebaseCrashlytics.instance.setCustomKey(
    'build_number',
    AppInfo.buildNumber,
  );

  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  final container = ProviderContainer();

  container.read(securityLifecycleProvider);

  await container.read(databaseProvider).customSelect('SELECT 1').get();

  return container;
}
