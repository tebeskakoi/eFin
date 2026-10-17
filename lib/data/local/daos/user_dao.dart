import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/user_table.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  Future<void> create(UsersCompanion user) => into(users).insert(user);
  Future<List<User>> getAll() => select(users).get();

  Stream<User?> watch(String uuid) {
    return (select(
      users,
    )..where((w) => w.uuid.equals(uuid))).watchSingleOrNull();
  }
}
