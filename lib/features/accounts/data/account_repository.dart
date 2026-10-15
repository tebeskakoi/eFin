import 'dart:convert';

import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/firestore/account_firestore.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/onboarding/data/workspace_initializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class AccountRepository extends BaseRepository {
  AccountRepository(this._accountDao, this._syncService);

  final AccountDao _accountDao;
  final SyncService _syncService;

  Future<Result<AppError?>> create() async {
    final workspace = await WorkspaceInitializer.I.ensureWorkspace();
    final uuid = const Uuid().v4();
    final now = DateTime.now();

    final account = Account(
      uuid: uuid,
      workspaceUuid: workspace.uuid,
      type: AccountType.debit,
      currencyCode: workspace.currencyCode,
      initialBalance: 0,
      createdAt: now,
      updatedAt: now,
    );

    final result = await safeWrite(
      () => _accountDao.create(account.toCompanion(true)),
    );
    if (result.isFailure) return result;

    await _syncService.enqueue(
      entityType: 'accounts',
      entityUuid: uuid,
      action: 'create',
      payload: jsonEncode(AccountFirestore.toFirestore(account)),
    );

    return const Success(null);
  }

  Future<Result<List<Account>>> getAll() async {
    final workspace = await WorkspaceInitializer.I.ensureWorkspace();
    return safeRead(
      () async => Success(await _accountDao.getByWorkspaceUuid(workspace.uuid)),
    );
  }
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(
    ref.read(accountDaoProvider),
    ref.read(syncServiceProvider),
  );
});
