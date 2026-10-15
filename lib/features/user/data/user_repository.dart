import 'dart:convert';
import 'dart:math';

import 'package:fintuck/core/enums/user_first_day_of_week.dart';
import 'package:fintuck/core/enums/user_time_format.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/app_state_dao.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/firestore/user_firestore.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class UserRepository extends BaseRepository {
  static final _random = Random.secure();
  static const _letters = 'abcdefghijklmnopqrstuvwxyz';
  static const _lettersAndDigits = 'abcdefghijklmnopqrstuvwxyz0123456789';
  static const _tagLength = 12;

  UserRepository(this._userDao, this._appStateDao, this._syncService);

  final UserDao _userDao;
  final AppStateDao _appStateDao;
  final SyncService _syncService;

  Future<Result<AppError?>> create() async {
    final hasUserResult = await hasCurrentUser();
    if (hasUserResult.isFailure) return Failure(hasUserResult.errorOrNull!);
    if (hasUserResult.valueOrNull!) return Failure(UserAlreadyExists());

    final uuid = const Uuid().v4();
    final now = DateTime.now();
    final user = User(
      uuid: uuid,
      tag: _randomTag(),
      dateFormat: 'D MMMM YYYY',
      timeFormat: UserTimeFormat.h24,
      firstDayOfWeek: UserFirstDayOfWeek.monday,
      createdAt: now,
      updatedAt: now,
    );

    final result = await safeWrite(() async {
      await _userDao.create(user.toCompanion(true));
      await _appStateDao.setActiveUserUuid(uuid);
    });
    if (result.isFailure) return result;

    await _syncService.enqueue(
      entityType: 'users',
      entityUuid: uuid,
      action: 'create',
      payload: jsonEncode(UserFirestore.toFirestore(user)),
    );

    return result;
  }

  Future<Result<bool>> hasCurrentUser() =>
      safeRead(() async => Success(await _appStateDao.getActiveUser() != null));

  String _randomTag() {
    final first = _letters[_random.nextInt(_letters.length)];
    final rest = List.generate(
      _tagLength - 1,
      (_) => _lettersAndDigits[_random.nextInt(_lettersAndDigits.length)],
    ).join();

    return '$first$rest';
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(
    ref.read(userDaoProvider),
    ref.read(appStateDaoProvider),
    ref.read(syncServiceProvider),
  );
});
