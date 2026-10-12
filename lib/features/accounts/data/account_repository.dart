import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/features/onboarding/data/workspace_initializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class AccountRepository extends BaseRepository {
  AccountRepository(this._accountDao);

  final AccountDao _accountDao;

  Future<Result<AppError?>> create() async {
    final workspace = await WorkspaceInitializer.I.ensureWorkspace();

    return safeWrite(() async {
      await _accountDao.create(
        AccountsCompanion.insert(
          uuid: const Uuid().v4(),
          workspaceUuid: workspace.uuid,
          type: AccountType.debit,
          currencyCode: workspace.currencyCode,
        ),
      );
    });
  }

  Future<Result<List<Account>>> getAll() async {
    final workspace = await WorkspaceInitializer.I.ensureWorkspace();
    return safeRead(
      () async => Success(await _accountDao.getByWorkspaceUuid(workspace.uuid)),
    );
  }
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(ref.read(accountDaoProvider));
});
