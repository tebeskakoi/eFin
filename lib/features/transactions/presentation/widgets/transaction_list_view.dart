import 'package:fintuck/core/extensions/context_extensions.dart';
import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/data/local/models/enriched_transaction.dart';
import 'package:fintuck/features/transactions/presentation/widgets/date_divider.dart';
import 'package:fintuck/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:fintuck/shared/widgets/base/app_divider.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class TransactionListView extends StatelessWidget {
  const TransactionListView({
    super.key,
    required this.transactions,
    this.showDateDividers = false,
    this.onDelete,
  });

  final List<EnrichedTransaction> transactions;
  final bool showDateDividers;
  final void Function(EnrichedTransaction)? onDelete;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) return const SizedBox.shrink();

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      padding: EdgeInsets.zero,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s8),
      itemBuilder: (_, index) {
        final current = transactions[index];
        final isFirst = index == 0;
        final isNewDate = _isNewDate(index, current);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            if (showDateDividers && isNewDate)
                DateDivider(dateTime: current.date),

            if (!isFirst && (!showDateDividers || !isNewDate))
                const Padding(
                  padding: EdgeInsets.only(left: 48),
                  child: AppDivider(),
                ),

            _SlidableTransactionRow(
              transaction: current,
              onDelete: onDelete,
            ),
          ],
        );
      },
    );
  }

  bool _isNewDate(int index, EnrichedTransaction current) {
    if (index == 0) return true;
    final previous = transactions[index - 1];
    return current.date.day != previous.date.day ||
        current.date.month != previous.date.month ||
        current.date.year != previous.date.year;
  }
}

class _SlidableTransactionRow extends StatelessWidget {
  const _SlidableTransactionRow({required this.transaction, this.onDelete});

  final EnrichedTransaction transaction;
  final void Function(EnrichedTransaction)? onDelete;

  @override
  Widget build(BuildContext context) {
    if (onDelete == null) return TransactionRow(transaction);

    return Slidable(
      key: ValueKey(transaction.uuid),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.15,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: AppIconButton(
                icon: Icons.delete_rounded,
                onTap: () => onDelete!(transaction),
                backgroundColor: context.colors.negative,
                foregroundColor: context.colors.textInverse,
              ),
            ),
          ),
        ],
      ),
      child: TransactionRow(transaction),
    );
  }
}
