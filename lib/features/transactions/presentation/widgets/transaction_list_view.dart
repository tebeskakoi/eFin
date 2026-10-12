import 'package:fintuck/core/theme/tokens/app_spacing.dart';
import 'package:fintuck/core/theme/theme_extensions.dart';
import 'package:fintuck/data/local/models/enriched_transaction.dart';
import 'package:fintuck/features/transactions/presentation/widgets/transaction_row.dart';
import 'package:fintuck/shared/widgets/base/app_icon_button.dart';
import 'package:fintuck/features/transactions/presentation/widgets/date_divider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class TransactionListView extends StatelessWidget {
  const TransactionListView({
    super.key,
    required this.transactions,
    this.showDateDividers = false,
    this.onDelete,
    this.padding,
  });

  final List<EnrichedTransaction> transactions;
  final bool showDateDividers;
  final void Function(EnrichedTransaction)? onDelete;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) return const SizedBox.shrink();

    return ListView.builder(
      shrinkWrap: true,
      physics: showDateDividers
          ? null
          : const NeverScrollableScrollPhysics(),
      itemCount: transactions.length,
      padding: padding,
      itemBuilder: (context, index) {
        final current = transactions[index];
        final isLast = index == transactions.length - 1;
        final showDivider = showDateDividers && _isNewDate(index, current);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showDivider) ...[
              DateDivider(dateTime: current.date),
              const SizedBox(height: AppSpacing.s8),
            ],
            _SlidableTransactionRow(
              transaction: current,
              onDelete: onDelete,
            ),
            if (!isLast) const SizedBox(height: AppSpacing.s8),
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
  const _SlidableTransactionRow({
    required this.transaction,
    this.onDelete,
  });

  final EnrichedTransaction transaction;
  final void Function(EnrichedTransaction)? onDelete;

  @override
  Widget build(BuildContext context) {
    if (onDelete == null) return TransactionRow(transaction);

    final colors = Theme.of(context).extension<AppCustomColors>()!;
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
                backgroundColor: colors.negative,
                foregroundColor: colors.textInverse,
              ),
            ),
          ),
        ],
      ),
      child: TransactionRow(transaction),
    );
  }
}
