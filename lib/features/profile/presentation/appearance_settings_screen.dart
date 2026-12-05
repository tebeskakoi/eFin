import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/theme_mode_provider.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/composite/app_segmented_control.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(
        left: AppSpacing.s16,
        right: AppSpacing.s16,
        top: AppSpacing.s16,
        bottom: AppSpacing.s128,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppText(l10n.appearanceThemeSectionTitle, style: AppTypography.textH3),
          const SizedBox(height: AppSpacing.s16),
          AppSegmentedControl(
            segments: {
              ThemeMode.system: l10n.appearanceThemeModeSystem,
              ThemeMode.light: l10n.appearanceThemeModeLight,
              ThemeMode.dark: l10n.appearanceThemeModeDark,
            },
            activeSegment: mode,
            onSelectionChanged: ref.read(themeModeProvider.notifier).set,
          ),
        ],
      ),
    );
  }
}
