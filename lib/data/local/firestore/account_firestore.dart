import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/data/local/database.dart';

extension AccountFirestore on Account {
  static Account fromFirestore(Map<String, dynamic> data) {
    return Account(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspace_uuid'] as String,
      type: AccountType.values.byName(data['type'] as String),
      name: data['name'] as String?,
      iconCode: data['icon_code'] as String?,
      currencyCode: data['currency_code'] as String,
      initialBalance: (data['initial_balance'] as num).toInt(),
      bankName: data['bank_name'] as String?,
      last4Digits: data['last_4_digits'] as String?,
      debtUuid: data['debt_uuid'] as String?,
      cashbackLimit: (data['cashback_limit'] as num?)?.toInt(),
      archivedAt: (data['archived_at'] as Timestamp?)?.toDate(),
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Account acc) {
    return {
      'uuid': acc.uuid,
      'workspace_uuid': acc.workspaceUuid,
      'type': acc.type.name,
      'name': acc.name,
      'icon_code': acc.iconCode,
      'currency_code': acc.currencyCode,
      'initial_balance': acc.initialBalance,
      'bank_name': acc.bankName,
      'last_4_digits': acc.last4Digits,
      'debt_uuid': acc.debtUuid,
      'cashback_limit': acc.cashbackLimit,
      'archived_at': acc.archivedAt != null
          ? Timestamp.fromDate(acc.archivedAt!)
          : null,
      'created_at': Timestamp.fromDate(acc.createdAt),
      'updated_at': Timestamp.fromDate(acc.updatedAt),
    };
  }
}
