import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/data/local/database.dart';

extension AccountFirestore on Account {
  static Account fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Account(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspaceUuid'] as String,
      type: AccountType.values.byName(data['type'] as String),
      name: data['name'] as String?,
      iconCode: data['iconCode'] as String?,
      currencyCode: data['currencyCode'] as String,
      initialBalance: data['initialBalance'] as int,
      bankName: data['bankName'] as String?,
      last4Digits: data['last4Digits'] as String?,
      debtUuid: data['debtUuid'] as String?,
      cashbackLimit: data['cashbackLimit'] as int?,
      archivedAt: (data['archivedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Account acc) {
    return {
      'uuid': acc.uuid,
      'workspaceUuid': acc.workspaceUuid,
      'type': acc.type.name,
      'name': acc.name,
      'iconCode': acc.iconCode,
      'currencyCode': acc.currencyCode,
      'initialBalance': acc.initialBalance,
      'bankName': acc.bankName,
      'last4Digits': acc.last4Digits,
      'debtUuid': acc.debtUuid,
      'cashbackLimit': acc.cashbackLimit,
      'archivedAt': acc.archivedAt == null
          ? null
          : Timestamp.fromDate(acc.archivedAt!),
      'createdAt': Timestamp.fromDate(acc.createdAt),
      'updatedAt': Timestamp.fromDate(acc.updatedAt),
    };
  }
}
