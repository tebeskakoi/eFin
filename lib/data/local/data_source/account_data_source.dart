import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/account.dart';
import 'package:isar/isar.dart';

base mixin AccountDataSource on LocalDataSourceBase {
  Future<void> putAccount(Account account) async {
    await init();
    await write(() => isar.accounts.put(account));
  }

  Future<List<Account>> getAccountsByWorkspace(String workspaceUuid) async {
    await init();
    return isar.accounts.where().workspaceIdEqualTo(workspaceUuid).findAll();
  }
}
