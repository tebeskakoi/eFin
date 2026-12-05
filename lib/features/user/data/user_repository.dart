import 'dart:math';

import 'package:drift/drift.dart';
import 'package:fintuck/core/enums/onboarding_step.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/user/domain/user_constants.dart';
import 'package:fintuck/features/user/domain/user_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class UserRepository extends BaseRepository {
  static final _random = Random.secure();

  UserRepository(super._appStateDao, this._syncService, this._userDao);

  final SyncService _syncService;
  final UserDao _userDao;

  Future<Result<User>> create({String? firebaseUid, String? name}) async {
    logAction('Create user');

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
    final trimmedName = name?.trim();

    if (trimmedName != null && trimmedName.isEmpty) {
      return Failure(EmptyUserName());
    }
    if (trimmedName != null &&
        trimmedName.length > UserConstants.maxNameLength) {
      return Failure(UserNameTooLong());
    }

    final user = User(
      uuid: const Uuid().v4(),
      firebaseUid: firebaseUid,
      tag: _randomTag(),
      name: trimmedName,
      dateFormat: UserConstants.defaultDateFormat,
      timeFormat: UserConstants.defaultTimeFormat,
      firstDayOfWeek: UserConstants.defaultFirstDayOfWeek,
      completedOnboardings: '',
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
    yield* appStateDao.watchActiveUser().asyncMap(
      (u) => u == null ? Failure(ActiveUserNotFound()) : Success(u),
    );
  }

  Future<Result<bool>> hasActiveUser() =>
      safeRead(() async => await appStateDao.getActiveUser() != null);

  Future<Result<void>> completeOnboarding(
    OnboardingStep step, {
    bool enqueue = true,
  }) async {
    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);
    final user = userResult.valueOrNull;
    if (user == null) return Failure(ActiveUserNotFound());

    final updatedSet = {...user.completedOnboardingSet, step};
    final stringValue = updatedSet.map((e) => e.name).join(',');

    final result = await safeWrite(() async {
      await _userDao.updateByUuid(
        user.uuid,
        UsersCompanion(
          completedOnboardings: Value(stringValue),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
    if (result.isFailure) return result;

    if (enqueue) {
      await _syncService.enqueue(entityType: 'users', action: 'edit');
    }

    return const Success(null);
  }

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
    ref.read(syncServiceProvider),
    ref.read(userDaoProvider),
  );
});
