import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/account_table.dart';

part 'account_dao.g.dart';

@DriftAccessor(tables: [Accounts])
class AccountDao extends DatabaseAccessor<AppDatabase> with _$AccountDaoMixin {
  AccountDao(super.db);

  Future<void> create(AccountsCompanion account) =>
      into(accounts).insert(account);

  Future<Account?> get(String uuid) =>
      (select(accounts)..where((t) => t.uuid.equals(uuid))).getSingleOrNull();

  Future<List<Account>> getByWorkspaceUuid(String workspaceUuid) => (select(
    accounts,
  )..where((t) => t.workspaceUuid.equals(workspaceUuid))).get();

  Future<Account?> getByUuidAndWorkspaceUuid(
    String workspaceUuid,
    String uuid,
  ) =>
      (select(accounts)..where(
            (t) => t.workspaceUuid.equals(workspaceUuid) & t.uuid.equals(uuid),
          ))
          .getSingleOrNull();

  Stream<List<Account>> watchByWorkspaceUuid(String workspaceUuid) => (select(
    accounts,
  )..where((f) => f.workspaceUuid.equals(workspaceUuid))).watch();

  Future<void> applySyncChange(AccountsCompanion remote) async {
    final uuid = remote.uuid.value;

    final local = await get(uuid);
    if (local == null) {
      await into(accounts).insert(remote);
      return;
    }
    if (!remote.updatedAt.value.isAfter(local.updatedAt)) return;

    await (update(accounts)..where((t) => t.uuid.equals(uuid))).write(remote);
  }
}
