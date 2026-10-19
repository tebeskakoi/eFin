import 'dart:async';

import 'package:fintuck/app/bootstrap.dart';
import 'package:fintuck/app/my_app.dart';
import 'package:fintuck/core/network/connectivity_service.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  final container = await bootstrap();

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));

  container.read(connectivityServiceProvider);

  final syncService = container.read(syncServiceProvider);
  unawaited(syncService.fullSync());
  unawaited(syncService.startRealtimeSync());
}
