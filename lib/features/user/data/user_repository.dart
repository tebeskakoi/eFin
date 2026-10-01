import 'dart:math';

import 'package:efin/core/enums/user_first_day_of_week.dart';
import 'package:efin/core/enums/user_time_format.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/data/local/dao/user_dao.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/database_providers.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class UserRepository extends BaseRepository {
  final UserDao _dao;

  UserRepository(this._dao);

  Future<bool> hasCurrentUser() async {
    return await _dao.getUser() != null;
  }

  Future<AppError?> create() async {
    try {
      final hasUser = await hasCurrentUser();
      if (hasUser) return UserAlreadyExists();

      final now = DateTime.now();
      return await safeWrite(
        () => _dao.createUser(
          UsersCompanion.insert(
            uuid: const Uuid().v4(),
            tag: _randomTag(),
            timeFormat: UserTimeFormat.h24,
            firstDayOfWeek: UserFirstDayOfWeek.monday,
            createdAt: now,
            updatedAt: now
          )
        ),
      );
    } catch (_) {
      return DatabaseError();
    }
  }

  String _randomTag() {
    const letters = 'abcdefghijklmnopqrstuvwxyz';
    const lettersAndDigits = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();

    final first = letters[random.nextInt(letters.length)];
    final rest = List.generate(
      11,
      (_) => lettersAndDigits[random.nextInt(lettersAndDigits.length)],
    ).join();

    return '$first$rest';
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.read(userDaoProvider));
});
