import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/user_table.dart';

part 'user_dao.g.dart';

@DriftAccessor(tables: [Users])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(super.db);

  Future<void> create(UsersCompanion user) => into(users).insert(user);

  Future<void> updateByUuid(String uuid, UsersCompanion user) =>
      (update(users)..where((u) => u.uuid.equals(uuid))).write(user);

  Future<User?> getByFirebaseUid(String uid) => (select(
    users,
  )..where((f) => f.firebaseUid.equals(uid))).getSingleOrNull();

  Future<User?> getByEmptyFirebaseUid() => (select(
    users,
  )..where((f) => f.firebaseUid.isNull())).getSingleOrNull();

  Future<List<User>> getAll() => select(users).get();

  Stream<User?> watch(String uuid) {
    return (select(
      users,
    )..where((w) => w.uuid.equals(uuid))).watchSingleOrNull();
  }

  Future<void> deleteByUuid(String uuid) =>
      (delete(users)..where((u) => u.uuid.equals(uuid))).go();


  Future<void> applySyncChange(UsersCompanion remote) async {
    final local = await getByFirebaseUid(remote.firebaseUid.value ?? '');
    if (local == null) return;

    if (!remote.updatedAt.value.isAfter(local.updatedAt)) return;

    await (update(
      users,
    )..where((t) => t.uuid.equals(local.uuid))).write(remote);
  }
}
