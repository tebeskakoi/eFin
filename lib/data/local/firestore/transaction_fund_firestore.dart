import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension TransactionFundFirestore on TransactionFund {
  static TransactionFund fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return TransactionFund(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspaceUuid'] as String,
      transactionUuid: data['transactionUuid'] as String,
      fundUuid: data['fundUuid'] as String,
      amount: data['amount'] as int,
      deletedAt: (data['deletedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(TransactionFund tf) {
    return {
      'uuid': tf.uuid,
      'workspaceUuid': tf.workspaceUuid,
      'transactionUuid': tf.transactionUuid,
      'fundUuid': tf.fundUuid,
      'amount': tf.amount,
      'deletedAt': tf.deletedAt?.toIso8601String(),
      'createdAt': tf.createdAt.toIso8601String(),
      'updatedAt': tf.updatedAt.toIso8601String(),
    };
  }
}
