import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/fund_table.dart';

part 'fund_dao.g.dart';

@DriftAccessor(tables: [Funds])
class FundDao extends DatabaseAccessor<AppDatabase> with _$FundDaoMixin {
  FundDao(super.db);

  Future<void> create(FundsCompanion fund) => into(funds).insert(fund);

  Future<void> bulkCreate(List<FundsCompanion> fundsList) =>
      batch((b) => b.insertAll(funds, fundsList));

  Future<void> bulkUpdate(List<FundsCompanion> fundsList) {
    return batch((b) {
      for (final fund in fundsList) {
        b.update(funds, fund, where: (f) => f.uuid.equals(fund.uuid.value));
      }
    });
  }

  Future<Fund?> get(String uuid) =>
      (select(funds)..where((t) => t.uuid.equals(uuid))).getSingleOrNull();

  Future<List<Fund>> getByWorkspaceUuid(String workspaceUuid) => (select(
    funds,
  )..where((f) => f.workspaceUuid.equals(workspaceUuid))).get();

  Stream<List<Fund>> watchByWorkspaceUuid(String workspaceUuid) => (select(
    funds,
  )..where((f) => f.workspaceUuid.equals(workspaceUuid))).watch();

  Future<List<Fund>> getByUuids(List<String> uuids) =>
      (select(funds)..where((f) => f.uuid.isIn(uuids))).get();

  Future<List<String>> getUuidsByWorkspaceUuid(String workspaceUuid) =>
      (select(funds)..where((f) => f.workspaceUuid.equals(workspaceUuid)))
          .map((f) => f.uuid)
          .get();

  Future<bool> existInWorkspaceByUuid(
    String workspaceUuid,
    String uuid,
  ) async =>
      (await (select(funds)..where(
            (f) => f.workspaceUuid.equals(workspaceUuid) & f.uuid.equals(uuid),
          ))
          .getSingleOrNull()) !=
      null;

  Future<bool> allExistInWorkspace(
    String workspaceUuid,
    List<String> uuids,
  ) async {
    if (uuids.isEmpty) return false;

    final count = await funds
        .count(
          where: (f) =>
              f.workspaceUuid.equals(workspaceUuid) & f.uuid.isIn(uuids),
        )
        .getSingle();

    return count == uuids.toSet().length;
  }


  Future<void> applySyncChange(FundsCompanion remote) async {
    final uuid = remote.uuid.value;

    final local = await get(uuid);
    if (local == null) {
      await into(funds).insert(remote);
      return;
    }
    if (!remote.updatedAt.value.isAfter(local.updatedAt)) return;

    await (update(funds)..where((t) => t.uuid.equals(uuid))).write(remote);
  }
}
