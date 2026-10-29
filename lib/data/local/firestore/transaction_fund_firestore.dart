import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension TransactionFundFirestore on TransactionFund {
  static TransactionFund fromFirestore(Map<String, dynamic> data) {
    return TransactionFund(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspace_uuid'] as String,
      transactionUuid: data['transaction_uuid'] as String,
      fundUuid: data['fund_uuid'] as String,
      amount: (data['amount'] as num).toInt(),
      deletedAt: (data['deleted_at'] as Timestamp?)?.toDate(),
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(TransactionFund tf) {
    return {
      'uuid': tf.uuid,
      'workspace_uuid': tf.workspaceUuid,
      'transaction_uuid': tf.transactionUuid,
      'fund_uuid': tf.fundUuid,
      'amount': tf.amount,
      'deleted_at': tf.deletedAt != null
          ? Timestamp.fromDate(tf.deletedAt!)
          : null,
      'created_at': Timestamp.fromDate(tf.createdAt),
      'updated_at': Timestamp.fromDate(tf.updatedAt),
    };
  }
}
