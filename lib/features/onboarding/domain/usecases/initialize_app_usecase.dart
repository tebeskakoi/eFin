import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/features/accounts/data/account_repository.dart';
import 'package:fintuck/features/funds/data/fund_repository.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:fintuck/features/workspaces/data/workspace_repository.dart';

class InitializeAppUseCase {
  const InitializeAppUseCase({
    required this.userRepo,
    required this.workspaceRepo,
    required this.accountRepo,
    required this.fundRepo,
  });

  final UserRepository userRepo;
  final WorkspaceRepository workspaceRepo;
  final AccountRepository accountRepo;
  final FundRepository fundRepo;

  Future<AppError?> call({
    required List<({String name, int percent})> initialFunds,
  }) async {
    final hasUser = await userRepo.hasCurrentUser();
    if (hasUser.isFailure) return hasUser.errorOrNull;
    if (hasUser.valueOrNull == true) return null;

    final u = await userRepo.create();
    if (u.isFailure) return u.errorOrNull;

    final w = await workspaceRepo.create();
    if (w.isFailure) return w.errorOrNull;

    final a = await accountRepo.create();
    if (a.isFailure) return a.errorOrNull;

    final f = await fundRepo.createSeed(initialFunds: initialFunds);
    if (f.isFailure) return f.errorOrNull;

    return null;
  }
}
