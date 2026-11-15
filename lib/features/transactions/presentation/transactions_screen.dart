import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/statistics/presentation/widgets/quick_stats_card.dart';
import 'package:fintuck/features/transactions/data/transaction_repository.dart';
import 'package:fintuck/features/transactions/data/transactions_list_provider.dart';
import 'package:fintuck/features/transactions/presentation/widgets/transaction_list_view.dart';
import 'package:fintuck/shared/widgets/base/app_dialog_button.dart';
import 'package:fintuck/shared/widgets/layout/app_alert_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      spacing: AppSpacing.s8,
      children: [
        Row(
          spacing: AppSpacing.s8,
          children: [
            Expanded(
              child: QuickStatsCard(
                title: context.l10n.statsCurrentMonthTitle,
                month: DateTime.now(),
              ),
            ),
            Expanded(
              child: QuickStatsCard(
                title: context.l10n.statsPreviousMonthTitle,
                month: DateTime(DateTime.now().year, DateTime.now().month - 1),
              ),
            ),
          ],
        ),
        ref
            .watch(transactionsListProvider)
            .when(
              data: (transactions) {
                if (transactions.isFailure) {
                  debugPrint(transactions.errorOrNull.toString());
                }
                return TransactionListView(
                  transactions: transactions.valueOrNull ?? [],
                  onDelete: (tx) => _deleteTransaction(context, ref, tx),
                  showDateDividers: true,
                );
              },
              error: (error, stackTrace) => const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
            ),
      ],
    );
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    WidgetRef ref,
    Transaction tx,
  ) async {
    final l10n = context.l10n;
    final appStateDao = ref.read(appStateDaoProvider);
    final askBeforeDelete = await appStateDao.getAskBeforeDeleteTransaction();

    if (askBeforeDelete) {
      if (!context.mounted) return;
      await AppAlertDialog.show(
        context,
        title: l10n.transactionDeleteDialogTitle,
        content: l10n.transactionDeleteDialogContent,
        showDontAskAgain: true,
        firstButtonBuilder: (_) => AppDialogButton(
          l10n.transactionDeleteDialogCancel,
          type: AppDialogButtonType.cancel,
        ),
        secondButtonBuilder: (dontAskAgain) => AppDialogButton(
          l10n.transactionDeleteDialogConfirm,
          type: AppDialogButtonType.destructive,
          action: () async {
            if (dontAskAgain) {
              await appStateDao.setAskBeforeDeleteTransaction(false);
            }
            await _performDelete(ref, tx);
          },
        ),
      );
    } else {
      await _performDelete(ref, tx);
    }
  }

  Future<void> _performDelete(WidgetRef ref, Transaction tx) async {
    final result = await ref
        .read(transactionRepositoryProvider)
        .delete(tx.uuid);
    if (result.isFailure) debugPrint(result.errorOrNull.toString());
  }
}
