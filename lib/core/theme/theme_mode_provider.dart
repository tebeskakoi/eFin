import 'package:fintuck/data/local/database_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeModeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    return ref.read(appStateDaoProvider).getThemeMode();
  }

  Future<void> set(ThemeMode mode) async {
    state = AsyncData(mode);
    await ref.read(appStateDaoProvider).setThemeMode(mode);
  }
}

final themeModeProvider = AsyncNotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
