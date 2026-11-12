import 'package:fintuck/data/local/database.dart';

class EnrichedTransaction extends Transaction {
  List<String> fundsName;
  String? categoryName;
  Account? account;

  EnrichedTransaction(
    Transaction transaction, {
    this.fundsName = const [],
    this.categoryName,
    this.account,
  }) : super(
         uuid: transaction.uuid,
         workspaceUuid: transaction.workspaceUuid,
         type: transaction.type,
         amount: transaction.amount,
         currencyCode: transaction.currencyCode,
         accountUuid: transaction.accountUuid,
         transferAccountUuid: transaction.transferAccountUuid,
         categoryUuid: transaction.categoryUuid,
         date: transaction.date,
         counterparty: transaction.counterparty,
         comment: transaction.comment,
         cashbackRuleUuid: transaction.cashbackRuleUuid,
         cashbackAmount: transaction.cashbackAmount,
         debtUuid: transaction.debtUuid,
         regularTransactionUuid: transaction.regularTransactionUuid,
         mediaUuid: transaction.mediaUuid,
         refundOfUuid: transaction.refundOfUuid,
         isExcludedFromStats: transaction.isExcludedFromStats,
         deletedAt: transaction.deletedAt,
         createdAt: transaction.createdAt,
         updatedAt: transaction.updatedAt,
       );
}
