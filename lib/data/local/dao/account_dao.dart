import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/account_table.dart';

part 'account_dao.g.dart';

@DriftAccessor(tables: [Accounts])
class AccountDao extends DatabaseAccessor<AppDatabase> with _$AccountDaoMixin {
  AccountDao(super.db);

  Future<void> createAccount(AccountsCompanion account) async {
    await into(accounts).insert(account);
  }

  Future<List<Account>> getAccountsByWorkspace(String workspaceId) async {
    return (select(accounts)..where((t) => t.workspaceId.equals(workspaceId))).get();
  }
}