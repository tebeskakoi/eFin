import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/account_table.dart';

part 'account_dao.g.dart';

@DriftAccessor(tables: [Accounts])
class AccountDao extends DatabaseAccessor<AppDatabase> with _$AccountDaoMixin {
  AccountDao(super.db);

  Future<void> create(AccountsCompanion account) =>
      into(accounts).insert(account);

  Future<List<Account>> getByWorkspaceUuid(String workspaceUuid) => (select(
    accounts,
  )..where((t) => t.workspaceUuid.equals(workspaceUuid))).get();
}
