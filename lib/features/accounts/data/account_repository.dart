import 'dart:async';

import 'package:drift/drift.dart';
import 'package:fintuck/core/analytics/analytics.dart';
import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/analytics/events/financial_events.dart';
import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/daos/fund_dao.dart';
import 'package:fintuck/data/local/daos/transaction_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/models/enriched_account.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/accounts/domain/account_constants.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/transactions/domain/transaction_constants.dart';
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
    this._fundDao,
    this._analytics,
  );

  final SyncService _syncService;
  final AccountDao _accountDao;
  final FundDao _fundDao;
  final TransactionDao _transactionDao;
  final Analytics _analytics;

  Future<Result<Account>> create({
    AccountType accountType = AccountConstants.defaultType,
    String? name,
    String? bankName,
    int initialBalance = 0,
    bool enqueue = true,
  }) async {
    logAction('Create account');
    unawaited(_analytics.track(const AccountCreated()));

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final now = DateTime.now();
    final trimmedName = name?.trim();
    String? finalBankName;

    if (trimmedName != null) {
      if (trimmedName.isEmpty) return Failure(EmptyAccountName());
      if (trimmedName.length > AccountConstants.maxNameLength) {
        return Failure(AccountNameTooLong());
      }
    }
    if (accountType == AccountType.debit && bankName != null) {
      final trimmedBankName = bankName.trim();
      if (trimmedBankName.isNotEmpty) {
        if (trimmedBankName.length > AccountConstants.maxBankNameLength) {
          return Failure(AccountBankNameTooLong());
        }
        finalBankName = trimmedBankName;
      }
    }
    if (initialBalance < TransactionConstants.minAmount) {
      return Failure(InvalidAccountInitialBalance());
    }
    if (initialBalance > TransactionConstants.maxAmount) {
      return Failure(AccountInitialBalanceTooLarge());
    }

    final acc = Account(
      uuid: const Uuid().v4(),
      workspaceUuid: ws.uuid,
      type: accountType,
      name: trimmedName,
      currencyCode: ws.currencyCode,
      bankName: finalBankName,
      createdAt: now,
      updatedAt: now,
    );

    Transaction? initialTx;
    final List<TransactionFundsCompanion> txFunds = [];

    if (initialBalance > 0) {
      final fundsResult = await safeRead(
        () => _fundDao.getByWorkspaceUuid(ws.uuid),
      );
      if (fundsResult.isFailure) return Failure(fundsResult.errorOrNull!);

      final funds = fundsResult.valueOrNull!
          .where((f) => f.distributionPercent > 0)
          .toList();
      if (funds.isEmpty) return Failure(EmptyFundDivision());

      initialTx = Transaction(
        uuid: const Uuid().v4(),
        workspaceUuid: ws.uuid,
        type: TransactionType.initial,
        amount: initialBalance,
        currencyCode: acc.currencyCode,
        accountUuid: acc.uuid,
        date: now,
        isExcludedFromStats: !TransactionType.initial.affectsStats,
        createdAt: now,
        updatedAt: now,
      );

      var distributed = 0;
      for (var i = 0; i < funds.length; i++) {
        final f = funds[i];
        final isLast = i == funds.length - 1;

        final fundAmount = isLast
            ? initialBalance - distributed
            : initialBalance *
                  f.distributionPercent ~/
                  FundConstants.totalPercent;

        if (fundAmount == 0) continue;

        txFunds.add(
          TransactionFundsCompanion.insert(
            uuid: const Uuid().v4(),
            workspaceUuid: ws.uuid,
            transactionUuid: initialTx.uuid,
            fundUuid: f.uuid,
            amount: TransactionType.initial.sign * fundAmount,
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );
        distributed += fundAmount;
      }
    }

    final writeResult = await safeWrite(() async {
      await _accountDao.create(acc.toCompanion(true));
      if (initialTx != null) {
        await _transactionDao.createWithFunds(
          initialTx.toCompanion(true),
          txFunds,
        );
      }
    });
    if (writeResult.isFailure) return Failure(writeResult.errorOrNull!);

    if (enqueue) await _enqueueEntities(acc.uuid, initialTx?.uuid, txFunds);

    return Success(acc);
  }

  Future<Result<AppError?>> edit(
    String uuid, {
    String? name,
    String? bankName,
    bool enqueue = true,
  }) async {
    logAction('Edit account');
    unawaited(_analytics.track(const AccountEdited()));

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final trimmedName = name?.trim();
    final trimmedBankName = bankName?.trim();

    final validationError = _validateInput(
      name: trimmedName,
      bankName: trimmedBankName,
    );
    if (validationError.isFailure) return validationError;

    final existAccount = await safeRead(
      () => _accountDao.existInWorkspaceByUuid(ws.uuid, uuid),
    );
    if (existAccount.isFailure) return Failure(existAccount.errorOrNull!);
    if (existAccount.valueOrNull! == false) return Failure(AccountNotFound());

    AccountsCompanion updatedAccount = AccountsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(DateTime.now()),
    );

    if (trimmedName != null) {
      updatedAccount = updatedAccount.copyWith(name: Value(trimmedName));
    }

    if (trimmedBankName != null) {
      final finalBankName = trimmedBankName.isEmpty ? null : trimmedBankName;
      updatedAccount = updatedAccount.copyWith(bankName: Value(finalBankName));
    }

    final result = await safeWrite(
      () => _accountDao.updateByUuid(uuid, updatedAccount),
    );
    if (result.isFailure) return result;

    return enqueue
        ? _syncService.enqueue(
            entityType: 'accounts',
            entityUuid: uuid,
            action: 'edit',
          )
        : const Success(null);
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

  Result<AppError?> _validateInput({String? name, String? bankName}) {
    if (name == null && bankName == null) {
      return Failure(NothingToUpdate());
    }

    if (name != null) {
      if (name.isEmpty) return Failure(EmptyAccountName());
      if (name.length > AccountConstants.maxNameLength) {
        return Failure(AccountNameTooLong());
      }
    }

    if (bankName != null && bankName.isNotEmpty) {
      if (bankName.length > AccountConstants.maxBankNameLength) {
        return Failure(AccountBankNameTooLong());
      }
    }

    return const Success(null);
  }

  Future<void> _enqueueEntities(
    String accountUuid,
    String? transactionUuid,
    List<TransactionFundsCompanion> txFunds,
  ) async {
    await _syncService.enqueue(
      entityType: 'accounts',
      entityUuid: accountUuid,
      action: 'create',
    );

    if (transactionUuid != null) {
      await _syncService.enqueue(
        entityType: 'transactions',
        entityUuid: transactionUuid,
        action: 'create',
      );
    }

    for (final tf in txFunds) {
      await _syncService.enqueue(
        entityType: 'transactionFunds',
        entityUuid: tf.uuid.value,
        action: 'create',
      );
    }
  }
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(
    ref.read(appStateDaoProvider),
    ref.read(syncServiceProvider),
    ref.read(accountDaoProvider),
    ref.read(transactionDaoProvider),
    ref.read(fundDaoProvider),
    ref.read(analyticsProvider),
  );
});
