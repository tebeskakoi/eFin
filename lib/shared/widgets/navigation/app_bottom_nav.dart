import 'package:fintuck/core/navigation/nav_tab.dart';
import 'package:fintuck/core/navigation/nav_tab_extension.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_radii.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/glass_container.dart';
import 'package:flutter/material.dart';

class AppBottomNav extends StatelessWidget {
  static const _durationAnimatedPositioned = Duration(milliseconds: 200);

  const AppBottomNav({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  final NavTab? currentTab;
  final ValueChanged<NavTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
      child: SizedBox(
        height: AppSizes.appBottomNavHeight,
        child: LayoutBuilder(
          builder: (_, constraints) {
            final itemWidth = constraints.maxWidth / NavTab.values.length;

            return Stack(
              children: [
                if (currentTab != null)
                  AnimatedPositioned(
                    duration: _durationAnimatedPositioned,
                    curve: Curves.easeOutCubic,
                    left: NavTab.values.indexOf(currentTab!) * itemWidth,
                    top: 0,
                    bottom: 0,
                    width: itemWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.tabActive,
                        borderRadius: AppRadii.fullAll,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    for (final tab in NavTab.values)
                      Expanded(
                        child: _AppBottomItem(
                          icon: tab.icon,
                          label: tab.label(AppLocalizations.of(context)),
                          onTap: () => onTabSelected(tab),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AppBottomItem extends StatelessWidget {
  const _AppBottomItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppCustomColors>()!;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: colors.textInverse, size: AppSizes.lIconSize),
            AppText(
              label,
              style: AppTypography.textMicro,
              color: colors.textInverse,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
