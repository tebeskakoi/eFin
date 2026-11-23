import 'package:fintuck/features/security/data/app_lock_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final securityLifecycleProvider = Provider<AppLifecycleListener>((ref) {
  final notifier = ref.read(appLockProvider.notifier);

  final listener = AppLifecycleListener(
    onPause: notifier.onBackground,
    onHide: notifier.onBackground,
    onResume: notifier.onForeground,
  );

  ref.onDispose(listener.dispose);
  return listener;
});
