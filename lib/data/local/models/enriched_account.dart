import 'package:fintuck/data/local/database.dart';

class EnrichedAccount extends Account {
  int? balance;

  EnrichedAccount(Account acc, {this.balance})
    : super(
        uuid: acc.uuid,
        workspaceUuid: acc.workspaceUuid,
        type: acc.type,
        name: acc.name,
        iconCode: acc.iconCode,
        currencyCode: acc.currencyCode,
        initialBalance: acc.initialBalance,
        bankName: acc.bankName,
        last4Digits: acc.last4Digits,
        debtUuid: acc.debtUuid,
        cashbackLimit: acc.cashbackLimit,
        archivedAt: acc.archivedAt,
        createdAt: acc.createdAt,
        updatedAt: acc.updatedAt,
      );
}
