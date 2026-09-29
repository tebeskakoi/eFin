import 'package:efin/core/navigation/nav_tab.dart';
import 'package:efin/core/theme/app_spacing.dart';
import 'package:efin/shared/widgets/bottom_nav_item.dart';
import 'package:efin/shared/widgets/glass_container.dart';
import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final NavTab currentTab;
  final ValueChanged<NavTab> onTabSelected;

  const BottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s32),
      child: Row(
        children: [
          for (final tab in NavTab.values)
            Expanded(
              child: BottomNavItem(
                icon: tab.icon,
                label: tab.label,
                isActive: tab == currentTab,
                onTap: () => onTabSelected(tab),
              ),
            ),
        ],
      ),
    );
  }
}
