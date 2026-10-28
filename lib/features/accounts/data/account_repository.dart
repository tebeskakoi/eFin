import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/firestore/account_firestore.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/accounts/domain/account_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class AccountRepository extends BaseRepository {
  AccountRepository(super._appStateDao, this._syncService, this._accountDao);

  final SyncService _syncService;
  final AccountDao _accountDao;

  Future<Result<Account>> create({bool enqueue = true}) async {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final now = DateTime.now();
    final acc = Account(
      uuid: const Uuid().v4(),
      workspaceUuid: ws.uuid,
      type: AccountConstants.defaultType,
      currencyCode: ws.currencyCode,
      initialBalance: 0,
      createdAt: now,
      updatedAt: now,
    );

    final result = await safeWrite(
      () => _accountDao.create(acc.toCompanion(true)),
    );
    if (result.isFailure) return Failure(result.errorOrNull!);

    if (enqueue) await _enqueue('create', acc);

    return Success(acc);
  }

  Future<void> _enqueue(String action, Account acc) async {
    final result = await _syncService.enqueue(
      entityType: 'accounts',
      entityUuid: acc.uuid,
      action: action,
      payload: AccountFirestore.toFirestore(acc),
    );
    if (result.isFailure) {
      debugPrint('enqueue failed for accounts/$action: ${result.errorOrNull}');
    }
  }
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(
    ref.read(appStateDaoProvider),
    ref.read(syncServiceProvider),
    ref.read(accountDaoProvider),
  );
});
