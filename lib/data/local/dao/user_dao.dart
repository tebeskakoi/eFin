import 'package:drift/drift.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/tables/user_table.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  Future<void> createUser(UsersCompanion user) async {
    await into(users).insert(user);
  }

  Future<User?> getUser() async {
    return (select(users)..limit(1)).getSingleOrNull();
  }
}
