import 'dart:math';

import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/user/domain/user_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class UserRepository extends BaseRepository {
  static final _random = Random.secure();

  UserRepository(super._appStateDao, this._userDao);

  final UserDao _userDao;

  Future<Result<User>> create({String? firebaseUid}) async {
    final usersResult = await safeRead(() => _userDao.getAll());
    if (usersResult.isFailure) return Failure(usersResult.errorOrNull!);
    final users = usersResult.valueOrNull!;

    final hasOffline = users.any((u) => u.firebaseUid == null);
    final hasOnline = users.any((u) => u.firebaseUid != null);
    if (firebaseUid == null && hasOffline) {
      return Failure(OfflineUserAlreadyExists());
    } else if (firebaseUid != null && hasOnline) {
      return Failure(OnlineUserAlreadyExists());
    }

    final now = DateTime.now();
    final user = User(
      uuid: const Uuid().v4(),
      firebaseUid: firebaseUid,
      tag: _randomTag(),
      dateFormat: UserConstants.defaultDateFormat,
      timeFormat: UserConstants.defaultTimeFormat,
      firstDayOfWeek: UserConstants.defaultFirstDayOfWeek,
      createdAt: now,
      updatedAt: now,
    );

    final result = await safeWrite(() async {
      await _userDao.create(user.toCompanion(true));
      await appStateDao.setActiveUserUuid(user.uuid);
    });
    if (result.isFailure) return Failure(result.errorOrNull!);

    return Success(user);
  }

  Stream<Result<User>> watchActive() async* {
    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) {
      yield Failure(userResult.errorOrNull!);
      return;
    }
    final user = userResult.valueOrNull;
    if (user == null) {
      yield Failure(ActiveUserNotFound());
      return;
    }

    yield* _userDao.watch(user.uuid).asyncMap((u) => Success(u!));
  }

  Future<Result<bool>> hasActiveUser() =>
      safeRead(() async => await appStateDao.getActiveUser() != null);

  String _randomTag() {
    const letters = UserConstants.letters;
    const tagLength = UserConstants.tagLength;
    const lettersAndDigits = UserConstants.lettersAndDigits;

    final first = letters[_random.nextInt(letters.length)];
    final rest = List.generate(
      tagLength - 1,
      (_) => lettersAndDigits[_random.nextInt(lettersAndDigits.length)],
    ).join();

    return '$first$rest';
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(
    ref.read(appStateDaoProvider),
    ref.read(userDaoProvider),
  );
});
