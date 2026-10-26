import 'dart:async';

import 'package:fintuck/app/bootstrap.dart';
import 'package:fintuck/app/my_app.dart';
import 'package:fintuck/app/startup_coordinator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  final container = await bootstrap();
  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
  unawaited(container.read(startupCoordinatorProvider).run());
}
