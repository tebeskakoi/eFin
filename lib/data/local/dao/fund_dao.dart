import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/fund_table.dart';

part 'fund_dao.g.dart';

@DriftAccessor(tables: [Funds])
class FundDao extends DatabaseAccessor<AppDatabase> with _$FundDaoMixin {
  FundDao(super.db);

  Future<void> upsertFunds(List<FundsCompanion> fundsList) async {
    await batch((b) => b.insertAllOnConflictUpdate(funds, fundsList));
  }

  Future<List<Fund>> getFundsByWorkspace(String workspaceUuid) async {
    return (select(funds)..where((t) => t.workspaceId.equals(workspaceUuid))).get();
  }

  Future<bool> hasAllFundsByWorkspaceAndUuids(
    String workspaceUuid,
    List<String> uuids,
  ) async {
    if (uuids.isEmpty) return false;

    final count = await funds.count(
      where: (f) =>
          f.workspaceId.equals(workspaceUuid) & f.uuid.isIn(uuids),
    ).getSingle();

    return count == uuids.toSet().length;
  }
}
