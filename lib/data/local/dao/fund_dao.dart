import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/fund_table.dart';

part 'fund_dao.g.dart';

@DriftAccessor(tables: [Funds])
class FundDao extends DatabaseAccessor<AppDatabase> with _$FundDaoMixin {
  FundDao(super.db);

  Future<void> bulkUpsert(List<FundsCompanion> fundsList) =>
      batch((b) => b.insertAllOnConflictUpdate(funds, fundsList));

  Future<List<Fund>> getByWorkspaceUuid(String workspaceUuid) =>
      (select(funds)..where((f) => f.workspaceUuid.equals(workspaceUuid))).get();

  Future<bool> allExistInWorkspace(String workspaceUuid, List<String> uuids) async {
    if (uuids.isEmpty) return false;

    final count = await funds.count(
      where: (f) => f.workspaceUuid.equals(workspaceUuid) & f.uuid.isIn(uuids),
    ).getSingle();

    return count == uuids.toSet().length;
  }
}
