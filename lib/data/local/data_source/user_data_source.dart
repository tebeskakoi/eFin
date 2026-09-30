import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/user.dart';
import 'package:isar/isar.dart';

base mixin UserDataSource on LocalDataSourceBase {
  Future<void> putUser(User user) async {
    await init();
    await write(() => isar.users.put(user));
  }

  Future<User?> getUserById(int id) async {
    await init();
    return isar.users.get(id);
  }

  Future<bool> hasUserById(int id) async {
    await init();
    return isar.users.where().idEqualTo(id).isNotEmpty();
  }
}
