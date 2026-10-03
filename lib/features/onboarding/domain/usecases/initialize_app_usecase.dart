import 'package:efin/core/error/app_error.dart';
import 'package:efin/features/accounts/data/account_repository.dart';
import 'package:efin/features/funds/data/fund_repository.dart';
import 'package:efin/features/user/data/user_repository.dart';
import 'package:efin/features/workspaces/data/workspace_repository.dart';

enum OnboardingError {
  userCreationFailed,
  workspaceCreationFailed,
  accountCreationFailed,
  fundsCreationFailed,
}

/// Сценарий первичного запуска: создаёт пользователя, пространство,
/// счёт и дефолтные фонды. Идемпотентен: если пользователь уже есть —
/// ничего не делает.
class InitializeAppUseCase {
  final UserRepository _userRepo;
  final WorkspaceRepository _workspaceRepo;
  final AccountRepository _accountRepo;
  final FundRepository _fundRepo;

  const InitializeAppUseCase({
    required this._userRepo,
    required this._workspaceRepo,
    required this._accountRepo,
    required this._fundRepo,
  });

  Future<AppError?> call() async {
    // Уже инициализировано — выходим.
    if ((await _userRepo.hasCurrentUser()).valueOrNull!) return null;

    // Порядок важен: workspace зависит от user, account — от workspace,
    // seed фондов — от workspace.
    if ((await _userRepo.create()).errorOrNull != null) {
      return (await _userRepo.create()).errorOrNull;
    }
    if ((await _workspaceRepo.create()).errorOrNull != null) {
      return (await _workspaceRepo.create()).errorOrNull;
    }
    if ((await _accountRepo.create()).errorOrNull != null) {
      return (await _accountRepo.create()).errorOrNull;
    }
    if ((await _fundRepo.createSeed()).errorOrNull != null) {
      return (await _fundRepo.createSeed()).errorOrNull;
    }

    return null;
  }
}