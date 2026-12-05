import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/extensions/nav_tab_extension.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/navigation/nav_tab.dart';
import 'package:fintuck/core/theme/tokens/app_sizes.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/funds/presentation/sheets/create_fund_sheet.dart';
import 'package:fintuck/features/transactions/presentation/sheets/create_transaction_sheet.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_fab.dart';
import 'package:fintuck/shared/widgets/navigation/app_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this._navigationShell});

  final StatefulNavigationShell _navigationShell;

  ShellConfig _getConfig(
    BuildContext context,
    String location,
    NavTab defaultTab,
  ) {
    final l10n = context.l10n;
    final defaultTitle = defaultTab.label(l10n);

    if (location == AppRoute.home.path) {
      return ShellConfig(
        title: defaultTitle,
        activeTab: defaultTab,
        extendBodyBehindAppBar: true,
        screenHandlesInsets: true,
        showAppBar: false,
        onFabPressed: () =>
            context.showAppBottomSheet((_) => const CreateTransactionSheet()),
      );
    }

    if (location == AppRoute.transactions.path) {
      return ShellConfig(
        title: defaultTitle,
        activeTab: defaultTab,
        onFabPressed: () =>
            context.showAppBottomSheet((_) => const CreateTransactionSheet()),
      );
    }

    if (location == AppRoute.funds.path) {
      return ShellConfig(
        title: defaultTitle,
        activeTab: defaultTab,
        onFabPressed: () =>
            context.showAppBottomSheet((_) => const CreateFundSheet()),
      );
    }

    if (location == AppRoute.userProfile.path) {
      return ShellConfig(title: l10n.userProfileHeader, showBackButton: true);
    }

    if (location == AppRoute.appearance.path) {
      return ShellConfig(title: l10n.appearanceHeader, showBackButton: true);
    }

    if (location == AppRoute.security.path) {
      return ShellConfig(title: l10n.securityHeader, showBackButton: true);
    }

    if (location == AppRoute.pinSetup.path) {
      return ShellConfig(
        title: l10n.pinSetupHeader,
        showBackButton: true,
        showBottomNavigationBar: false,
        screenHandlesInsets: true,
      );
    }

    if (location == AppRoute.aboutApp.path) {
      return ShellConfig(title: l10n.aboutAppHeader, showBackButton: true);
    }

    return ShellConfig(title: defaultTitle, activeTab: defaultTab);
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final defaultTab = NavTab.values[_navigationShell.currentIndex];

    final config = _getConfig(context, location, defaultTab);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: config.extendBodyBehindAppBar,
        appBar: config.showAppBar
            ? AppBar(
                leadingWidth: AppSizes.appBarLeadingWidth,
                leading: config.showBackButton
                    ? AppIconButton(onTap: context.pop, icon: Icons.chevron_left)
                    : null,
                title: AppText('${config.title} 🎄', style: AppTypography.textH2),
              )
            : null,
        body: config.screenHandlesInsets
            ? _navigationShell
            : SingleChildScrollView(
                padding: EdgeInsets.only(
                  left: AppSpacing.s16,
                  right: AppSpacing.s16,
                  top: AppSpacing.s16,
                  bottom: config.onFabPressed == null
                      ? AppSpacing.s128
                      : AppSpacing.s192,
                ),
                child: _navigationShell,
              ),
        floatingActionButton: config.onFabPressed != null
            ? AppFab(
                icon: Icons.add_rounded,
                onTap: config.onFabPressed!,
                semanticLabel: context.l10n.transactionFabCreateSemantic,
              )
            : null,
        bottomNavigationBar: config.showBottomNavigationBar
            ? Padding(
                padding: const EdgeInsets.only(
                  bottom: AppSpacing.s32,
                  left: AppSpacing.s16,
                  right: AppSpacing.s16,
                ),
                child: AppBottomNav(
                  currentTab: config.activeTab,
                  onTabSelected: (tab) => context.go(tab.route.path),
                ),
              )
            : null,
      ),
    );
  }
}

class ShellConfig {
  const ShellConfig({
    required this.title,
    this.activeTab,
    this.extendBodyBehindAppBar = false,
    this.screenHandlesInsets = false,
    this.onFabPressed,
    this.showAppBar = true,
    this.showBackButton = false,
    this.showBottomNavigationBar = true,
  });

  final String title;
  final NavTab? activeTab;
  final bool extendBodyBehindAppBar;
  final bool screenHandlesInsets;
  final VoidCallback? onFabPressed;
  final bool showAppBar;
  final bool showBackButton;
  final bool showBottomNavigationBar;
}
