import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:isar/isar.dart';

base mixin FundDataSource on LocalDataSourceBase {
  Future<void> putFunds(List<Fund> funds) async {
    await init();
    await write(() => isar.funds.putAll(funds));
  }

  Future<List<Fund>> getFundsByWorkspace(String workspaceUuid) async {
    await init();
    return isar.funds.where().workspaceIdEqualTo(workspaceUuid).findAll();
  }

  Future<bool> hasAllFundsByWorkspaceAndUuids(String workspaceUuid, List<String> uuids) async {
    await init();

    if (uuids.isEmpty) return false;

    final count = await isar.funds
        .where()
        .workspaceIdEqualTo(workspaceUuid)
        .filter()
        .anyOf(uuids, (q, uuid) => q.uuidEqualTo(uuid))
        .count();

    return count == uuids.length;
  }
}
