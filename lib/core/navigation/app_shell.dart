import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/extensions/nav_tab_extension.dart';
import 'package:fintuck/core/navigation/app_route.dart';
import 'package:fintuck/core/navigation/nav_tab.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/tokens/app_typography.dart';
import 'package:fintuck/features/transactions/presentation/sheets/create_transaction_sheet.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/base/app_text.dart';
import 'package:fintuck/shared/widgets/layout/app_fab.dart';
import 'package:fintuck/shared/widgets/navigation/app_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this._navigationShell});

  final StatefulNavigationShell _navigationShell;

  ShellConfig _getConfig(String location, NavTab defaultTab, AppLocalizations l10n) {
    if (location == AppRoute.home.path) {
      return ShellConfig(
        extendBodyBehindAppBar: true,
        screenHandlesInsets: true,
        title: defaultTab.label(l10n),
        activeTab: defaultTab,
      );
    }

    if (location == AppRoute.userProfile.path) {
      return ShellConfig(
        title: l10n.userProfileHeader,
        activeTab: null,
      );
    }

    return ShellConfig(
      title: defaultTab.label(l10n),
      activeTab: defaultTab,
    );
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final defaultTab = NavTab.values[_navigationShell.currentIndex];

    final config = _getConfig(location, defaultTab, context.l10n);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: config.extendBodyBehindAppBar,
        appBar: AppBar(title: AppText(config.title, style: AppTypography.textH1)),
        body: config.screenHandlesInsets
            ? _navigationShell
            : SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: AppSpacing.s16,
                  right: AppSpacing.s16,
                  top: AppSpacing.s16,
                  bottom: AppSpacing.s192,
                ),
                child: _navigationShell,
              ),
        floatingActionButton: AppFab(
          icon: Icons.add_rounded,
          onTap: () => _showCreateTransactionSheet(context),
          semanticLabel: context.l10n.transactionFabCreateSemantic,
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
            bottom: AppSpacing.s32,
            left: AppSpacing.s16,
            right: AppSpacing.s16,
          ),
          child: AppBottomNav(
            currentTab: config.activeTab,
            onTabSelected: (tab) => context.go(tab.route.path),
          ),
        ),
      ),
    );
  }

  void _showCreateTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const CreateTransactionSheet(),
    );
  }
}

class ShellConfig {
  const ShellConfig({
    required this.title,
    this.activeTab,
    this.extendBodyBehindAppBar = false,
    this.screenHandlesInsets = false,
  });

  final bool extendBodyBehindAppBar;
  final String title;
  final NavTab? activeTab;
  final bool screenHandlesInsets;
}
