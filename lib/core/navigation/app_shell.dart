import 'package:fintuck/core/navigation/nav_tab.dart';
import 'package:fintuck/core/navigation/nav_tab_extension.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/features/transactions/presentation/sheets/create_transaction_sheet.dart';
import 'package:fintuck/l10n/app_localizations.dart';
import 'package:fintuck/shared/widgets/layout/app_fab.dart';
import 'package:fintuck/shared/widgets/navigation/app_bottom_nav.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell _navigationShell;

  const AppShell({
    super.key,
    required this._navigationShell,
  });

  @override
  Widget build(BuildContext context) {
    final currentTab = NavTab.values[_navigationShell.currentIndex];
    final l10n = AppLocalizations.of(context);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: currentTab == NavTab.home,
        appBar: AppBar(
          title: Text(currentTab.label(l10n))
        ),
        body: _navigationShell,
        floatingActionButton: AppFab(
          icon: Icons.add_rounded,
          onTap: () => _showCreateTransactionSheet(context),
          semanticLabel: l10n.transactionFabCreateSemantic,
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.only(
            bottom: AppSpacing.s32,
            left: AppSpacing.s16,
            right: AppSpacing.s16,
          ),
          child: AppBottomNav(
            currentTab: currentTab,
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
