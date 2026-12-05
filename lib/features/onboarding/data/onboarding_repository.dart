import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/funds/data/fund_repository.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:fintuck/features/workspaces/data/workspace_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingRepository extends BaseRepository {
  OnboardingRepository(
    super._appStateDao,
    this._userRepo,
    this._workspaceRepo,
    this._fundRepo,
  );

  final UserRepository _userRepo;
  final WorkspaceRepository _workspaceRepo;
  final FundRepository _fundRepo;

  Future<Result<AppError?>> initializeNewUser({
    required List<({String name, int percent})> initialFunds,
    String? firebaseUid,
    String? userName,
  }) async {
    logAction('Initialize new user');

    final existing = await safeRead(() => appStateDao.getActiveUser());
    if (existing.isSuccess && existing.valueOrNull != null) {
      return const Success(null);
    }

    Result<User> userResult = await _userRepo.create(
      firebaseUid: firebaseUid,
      name: userName,
    );
    if (userResult.errorOrNull is EmptyUserName ||
        userResult.errorOrNull is UserNameTooLong) {
      userResult = await _userRepo.create(firebaseUid: firebaseUid);
    }
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);

    final wsResult = await _workspaceRepo.create(enqueue: false);
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);

    final fundsResult = await _fundRepo.createSeed(initialFunds: initialFunds);
    if (fundsResult.isFailure) return Failure(fundsResult.errorOrNull!);

    return const Success(null);
  }
}

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return OnboardingRepository(
    ref.read(appStateDaoProvider),
    ref.read(userRepositoryProvider),
    ref.read(workspaceRepositoryProvider),
    ref.read(fundRepositoryProvider),
  );
});
