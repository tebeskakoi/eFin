import 'package:fintuck/features/accounts/data/account_repository.dart';
import 'package:fintuck/features/funds/data/fund_repository.dart';
import 'package:fintuck/features/onboarding/domain/usecases/initialize_app_usecase.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:fintuck/features/workspaces/data/workspace_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final initializeAppUseCaseProvider = Provider<InitializeAppUseCase>((ref) {
  return InitializeAppUseCase(
    userRepo: ref.watch(userRepositoryProvider),
    workspaceRepo: ref.watch(workspaceRepositoryProvider),
    accountRepo: ref.watch(accountRepositoryProvider),
    fundRepo: ref.watch(fundRepositoryProvider),
  );
});
