import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, Timestamp;
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/data/local/database.dart';

extension TransactionFirestore on Transaction {
  static Transaction fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Transaction(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspaceUuid'] as String,
      type: TransactionType.values.byName(data['type'] as String),
      amount: data['amount'] as int,
      currencyCode: data['currencyCode'] as String,
      accountUuid: data['accountUuid'] as String?,
      transferAccountUuid: data['transferAccountUuid'] as String?,
      categoryUuid: data['categoryUuid'] as String?,
      date: (data['date'] as Timestamp).toDate(),
      counterparty: data['counterparty'] as String?,
      comment: data['comment'] as String?,
      cashbackRuleUuid: data['cashbackRuleUuid'] as String?,
      cashbackAmount: data['cashbackAmount'] as int?,
      debtUuid: data['debtUuid'] as String?,
      regularTransactionUuid: data['regularTransactionUuid'] as String?,
      mediaUuid: data['mediaUuid'] as String?,
      refundOfUuid: data['refundOfUuid'] as String?,
      isExcludedFromStats: data['isExcludedFromStats'] as bool,
      deletedAt: (data['deletedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Transaction tx) {
    return {
      'uuid': tx.uuid,
      'workspaceUuid': tx.workspaceUuid,
      'type': tx.type.name,
      'amount': tx.amount,
      'currencyCode': tx.currencyCode,
      'accountUuid': tx.accountUuid,
      'transferAccountUuid': tx.transferAccountUuid,
      'categoryUuid': tx.categoryUuid,
      'date': Timestamp.fromDate(tx.date),
      'counterparty': tx.counterparty,
      'comment': tx.comment,
      'cashbackRuleUuid': tx.cashbackRuleUuid,
      'cashbackAmount': tx.cashbackAmount,
      'debtUuid': tx.debtUuid,
      'regularTransactionUuid': tx.regularTransactionUuid,
      'mediaUuid': tx.mediaUuid,
      'refundOfUuid': tx.refundOfUuid,
      'isExcludedFromStats': tx.isExcludedFromStats,
      'deletedAt': tx.deletedAt == null
          ? null
          : Timestamp.fromDate(tx.deletedAt!),
      'createdAt': Timestamp.fromDate(tx.createdAt),
      'updatedAt': Timestamp.fromDate(tx.updatedAt),
    };
  }
}
