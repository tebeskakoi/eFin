import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/data/local/database.dart';

extension TransactionFirestore on Transaction {
  static Transaction fromFirestore(Map<String, dynamic> data) {
    return Transaction(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspace_uuid'] as String,
      type: TransactionType.values.byName(data['type'] as String),
      amount: (data['amount'] as num).toInt(),
      currencyCode: data['currency_code'] as String,
      accountUuid: data['account_uuid'] as String?,
      transferAccountUuid: data['transfer_account_uuid'] as String?,
      categoryUuid: data['category_uuid'] as String?,
      date: (data['date'] as Timestamp).toDate(),
      counterparty: data['counterparty'] as String?,
      comment: data['comment'] as String?,
      cashbackRuleUuid: data['cashback_rule_uuid'] as String?,
      cashbackAmount: (data['cashback_amount'] as num?)?.toInt(),
      debtUuid: data['debt_uuid'] as String?,
      regularTransactionUuid: data['regular_transaction_uuid'] as String?,
      mediaUuid: data['media_uuid'] as String?,
      refundOfUuid: data['refund_of_uuid'] as String?,
      isExcludedFromStats: data['is_excluded_from_stats'] as bool,
      deletedAt: (data['deleted_at'] as Timestamp?)?.toDate(),
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Transaction tx) {
    return {
      'uuid': tx.uuid,
      'workspace_uuid': tx.workspaceUuid,
      'type': tx.type.name,
      'amount': tx.amount,
      'currency_code': tx.currencyCode,
      'account_uuid': tx.accountUuid,
      'transfer_account_uuid': tx.transferAccountUuid,
      'category_uuid': tx.categoryUuid,
      'date': Timestamp.fromDate(tx.date),
      'counterparty': tx.counterparty,
      'comment': tx.comment,
      'cashback_rule_uuid': tx.cashbackRuleUuid,
      'cashback_amount': tx.cashbackAmount,
      'debt_uuid': tx.debtUuid,
      'regular_transaction_uuid': tx.regularTransactionUuid,
      'media_uuid': tx.mediaUuid,
      'refund_of_uuid': tx.refundOfUuid,
      'is_excluded_from_stats': tx.isExcludedFromStats,
      'deleted_at': tx.deletedAt != null
          ? Timestamp.fromDate(tx.deletedAt!)
          : null,
      'created_at': Timestamp.fromDate(tx.createdAt),
      'updated_at': Timestamp.fromDate(tx.updatedAt),
    };
  }
}
