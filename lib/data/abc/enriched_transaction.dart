import 'package:efin/data/local/database.dart';

class EnrichedTransaction extends Transaction {
  final List<String> fundsName;
  final String? categoryName;

  EnrichedTransaction({
    required Transaction transaction,
    this.fundsName = const [],
    this.categoryName,
  }) : super(
    uuid: transaction.uuid,
    workspaceId: transaction.workspaceId,
    type: transaction.type,
    amount: transaction.amount,
    currencyCode: transaction.currencyCode,
    accountId: transaction.accountId,
    transferAccountId: transaction.transferAccountId,
    categoryId: transaction.categoryId,
    date: transaction.date,
    counterparty: transaction.counterparty,
    comment: transaction.comment,
    cashbackRuleId: transaction.cashbackRuleId,
    cashbackAmount: transaction.cashbackAmount,
    debtId: transaction.debtId,
    regularTransactionId: transaction.regularTransactionId,
    mediaId: transaction.mediaId,
    refundOfId: transaction.refundOfId,
    isExcludedFromStats: transaction.isExcludedFromStats,
    createdAt: transaction.createdAt,
    updatedAt: transaction.updatedAt,
  );
}
