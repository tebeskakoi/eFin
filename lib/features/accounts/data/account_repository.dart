import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/daos/transaction_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/accounts/domain/account_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:uuid/uuid.dart';

enum AccountField { balance }

class AccountRepository extends BaseRepository {
  AccountRepository(
    super._appStateDao,
    this._syncService,
    this._accountDao,
    this._transactionDao,
  );

  final SyncService _syncService;
  final AccountDao _accountDao;
  final TransactionDao _transactionDao;

  Future<Result<Account>> create({bool enqueue = true}) async {
    logAction('Create account');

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

  Stream<Result<List<EnrichedAccount>>> watchAll({
    List<AccountField> fields = const [],
  }) async* {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) {
      yield Failure(wsResult.errorOrNull!);
      return;
    }
    final ws = wsResult.valueOrNull!;

    final accountsStream = _accountDao.watchByWorkspaceUuid(ws.uuid);

    if (!fields.any((u) => u == AccountField.balance)) {
      yield* accountsStream.map(
        (accounts) => Success(accounts.map(EnrichedAccount.new).toList()),
      );
      return;
    }

    yield* accountsStream.switchMap((accounts) {
      final accountUuids = accounts.map((f) => f.uuid).toList();
      final enriched = accounts.map(EnrichedAccount.new).toList();

      return _transactionDao.watchByAccountUuids(accountUuids).map((txs) {
        final balanceByAccount = <String, int>{};
        for (final tx in txs) {
          final accountUuid = tx.accountUuid;
          if (accountUuid == null) continue;
          balanceByAccount[accountUuid] =
              (balanceByAccount[accountUuid] ?? 0) + tx.type.sign * tx.amount;
        }
        for (final acc in enriched) {
          acc.balance = balanceByAccount[acc.uuid] ?? 0;
        }
        return Success(enriched);
      });
    });
  }

  Future<void> _enqueue(String action, Account acc) async {
    final result = await _syncService.enqueue(
      entityType: 'accounts',
      entityUuid: acc.uuid,
      action: action,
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
    ref.read(transactionDaoProvider),
  );
});
