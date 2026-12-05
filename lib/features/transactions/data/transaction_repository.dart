import 'dart:async';

import 'package:fintuck/core/analytics/analytics.dart';
import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/analytics/events/financial_events.dart';
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/daos/category_dao.dart';
import 'package:fintuck/data/local/daos/fund_dao.dart';
import 'package:fintuck/data/local/daos/transaction_dao.dart';
import 'package:fintuck/data/local/daos/transaction_fund_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/models/enriched_transaction.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/categories/data/category_repository.dart';
import 'package:fintuck/features/categories/domain/category_constants.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/transactions/domain/transaction_constants.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

enum TransactionField { categoryName, fundsName, account }

class TransactionRepository extends BaseRepository {
  TransactionRepository(
    super._appStateDao,
    this._analytics,
    this._syncService,
    this._accountDao,
    this._fundDao,
    this._categoryDao,
    this._categoryRepo,
    this._transactionDao,
    this._transactionFundDao,
  );

  final Analytics _analytics;
  final SyncService _syncService;
  final AccountDao _accountDao;
  final FundDao _fundDao;
  final CategoryDao _categoryDao;
  final CategoryRepository _categoryRepo;
  final TransactionDao _transactionDao;
  final TransactionFundDao _transactionFundDao;

  Future<Result<Transaction>> create({
    required TransactionType transactionType,
    required String accountUuid,
    required int amount,
    required Map<String, int> divisionByFunds,
    String? counterparty,
    String? category,
    DateTime? date,
    bool enqueue = true,
  }) async {
    logAction('Create transaction');
    unawaited(
      _analytics.track(
        TransactionCreated(
          transactionType: transactionType,
          fundsCount: divisionByFunds.length,
        ),
      ),
    );

    final trace = FirebasePerformance.instance.newTrace('transaction_create');
    await trace.start();

    try {
      final wsResult = await requireWorkspace();
      if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
      final ws = wsResult.valueOrNull!;

      final now = DateTime.now();
      final nonZeroDivisions = Map.fromEntries(
        divisionByFunds.entries.where((entry) => entry.value != 0),
      );
      final trimmedCounterparty = counterparty?.trim();
      final trimmedCategory = category?.trim();

      if (amount <= TransactionConstants.minAmount) {
        return Failure(InvalidTransactionAmount());
      }
      if (amount > TransactionConstants.maxAmount) {
        return Failure(TransactionAmountTooLarge());
      }
      if (nonZeroDivisions.isEmpty) return Failure(EmptyFundDivision());
      if (trimmedCounterparty != null && trimmedCounterparty.isEmpty) {
        return Failure(EmptyTransactionCounterparty());
      }
      if (trimmedCounterparty != null &&
          trimmedCounterparty.length >
              TransactionConstants.maxCounterpartyLength) {
        return Failure(TransactionCounterpartyTooLong());
      }
      if (trimmedCategory != null && trimmedCategory.isEmpty) {
        return Failure(EmptyTransactionCategory());
      }
      if (trimmedCategory != null &&
          trimmedCategory.length > CategoryConstants.maxNameLength) {
        return Failure(CategoryNameTooLong());
      }
      for (final divisionByFund in nonZeroDivisions.entries) {
        if (divisionByFund.value < FundConstants.minPercent ||
            divisionByFund.value > FundConstants.maxPercent) {
          return Failure(PercentageOutOfRange());
        }
      }
      if (nonZeroDivisions.values.fold(0, (a, b) => a + b) !=
          FundConstants.totalPercent) {
        return Failure(InvalidTotalPercentage());
      }

      final fundsCheck = await safeRead(
        () => _fundDao.allExistInWorkspace(
          ws.uuid,
          nonZeroDivisions.keys.toList(),
        ),
      );
      if (fundsCheck.isFailure) return Failure(fundsCheck.errorOrNull!);
      if (fundsCheck.valueOrNull != true) return Failure(FundNotFound());

      final accountResult = await safeRead(
        () => _accountDao.getByUuidAndWorkspaceUuid(ws.uuid, accountUuid),
      );
      if (accountResult.isFailure) return Failure(accountResult.errorOrNull!);

      final acc = accountResult.valueOrNull;
      if (acc == null) return Failure(AccountNotFound());

      final catResult = category != null
          ? await _categoryRepo.create(category)
          : null;
      if (catResult != null && catResult.isFailure) {
        return Failure(catResult.errorOrNull!);
      }
      final cat = catResult?.valueOrNull!;

      final tx = Transaction(
        uuid: const Uuid().v4(),
        workspaceUuid: ws.uuid,
        type: transactionType,
        amount: amount,
        currencyCode: acc.currencyCode,
        categoryUuid: cat?.uuid,
        date: date ?? now,
        accountUuid: acc.uuid,
        counterparty: trimmedCounterparty,
        isExcludedFromStats: !transactionType.affectsStats,
        createdAt: now,
        updatedAt: now,
      );

      final transactionFundsCompanions = <TransactionFundsCompanion>[];
      final transactionFunds = <TransactionFund>[];
      var distributed = 0;

      for (final d in nonZeroDivisions.entries) {
        final fundAmount = d == nonZeroDivisions.entries.last
            ? amount - distributed
            : amount * d.value ~/ FundConstants.totalPercent;

        if (fundAmount == 0) continue;

        final transactionFund = TransactionFund(
          uuid: const Uuid().v4(),
          workspaceUuid: ws.uuid,
          transactionUuid: tx.uuid,
          fundUuid: d.key,
          amount: transactionType.sign * fundAmount,
          createdAt: now,
          updatedAt: now,
        );

        transactionFunds.add(transactionFund);
        transactionFundsCompanions.add(transactionFund.toCompanion(true));
        distributed += fundAmount;
      }

      final result = await safeWrite(() {
        return _transactionDao.createWithFunds(
          tx.toCompanion(true),
          transactionFundsCompanions,
        );
      });
      if (result.isFailure) return Failure(result.valueOrNull!);

      if (enqueue) await _enqueue('create', tx.uuid, transactionFunds);

      return Success(tx);
    } finally {
      await trace.stop();
    }
  }

  Stream<Result<List<EnrichedTransaction>>> watchAll({
    int limit = 100,
    int? offset,
    List<TransactionField> fields = const [],
  }) async* {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) {
      yield Failure(wsResult.errorOrNull!);
      return;
    }
    final ws = wsResult.valueOrNull!;

    if (limit < 1) {
      yield Failure(InvalidLimit());
      return;
    }
    if (offset != null && offset < 0) {
      yield Failure(InvalidOffset());
      return;
    }

    yield* _transactionDao
        .watchRecentByWorkspaceUuid(ws.uuid, limit: limit, offset: offset)
        .asyncMap((transactions) async {
          final enriched = transactions.map(EnrichedTransaction.new).toList();

          final needCategory = fields.contains(TransactionField.categoryName);
          final needFunds = fields.contains(TransactionField.fundsName);
          final needAccount = fields.contains(TransactionField.account);

          if (enriched.isEmpty || !needCategory && !needFunds && !needAccount) {
            return Success(enriched);
          }

          final transactionUuids = enriched.map((t) => t.uuid).toList();
          final futures = <Future>[];

          if (needCategory) {
            futures.add(
              safeRead(
                () => _categoryDao.getByUuids(
                  enriched
                      .map((t) => t.categoryUuid)
                      .whereType<String>()
                      .toSet()
                      .toList(),
                ),
              ),
            );
          }

          if (needFunds) {
            futures.add(
              safeRead(
                () =>
                    _transactionFundDao.getByTransactionUuids(transactionUuids),
              ),
            );
          }

          if (needAccount) {
            futures.add(
              safeRead(() => _accountDao.getByWorkspaceUuid(ws.uuid)),
            );
          }

          final results = await Future.wait(futures);

          if (needCategory) {
            final categoryResult = results[0] as Result<List<Category>>;
            if (categoryResult.isFailure) {
              return Failure(categoryResult.errorOrNull!);
            }
            final categoryNames = {
              for (final c in categoryResult.valueOrNull!) c.uuid: c.name,
            };
            for (final t in enriched) {
              t.categoryName = categoryNames[t.categoryUuid];
            }
          }

          if (needFunds) {
            final tfResult =
                results[needCategory ? 1 : 0] as Result<List<TransactionFund>>;
            if (tfResult.isFailure) return Failure(tfResult.errorOrNull!);
            final transactionFunds = tfResult.valueOrNull!;

            final fundUuids = transactionFunds
                .map((tf) => tf.fundUuid)
                .toSet()
                .toList();
            final fundsResult = await safeRead(
              () => _fundDao.getByUuids(fundUuids),
            );
            if (fundsResult.isFailure) return Failure(fundsResult.errorOrNull!);
            final fundNames = {
              for (final f in fundsResult.valueOrNull!) f.uuid: f.name,
            };

            final namesByTransaction = <String, List<String>>{};
            for (final tf in transactionFunds) {
              final name = fundNames[tf.fundUuid];
              if (name != null) {
                (namesByTransaction[tf.transactionUuid] ??= []).add(name);
              }
            }

            for (final t in enriched) {
              t.fundsName = namesByTransaction[t.uuid] ?? [];
            }
          }

          if (needAccount) {
            final accResult =
                results[(needCategory ? 1 : 0) + (needFunds ? 1 : 0)]
                    as Result<List<Account>>;
            if (accResult.isFailure) return Failure(accResult.errorOrNull!);
            final accounts = accResult.valueOrNull!;

            final accountsByUuids = {for (final acc in accounts) acc.uuid: acc};

            for (final t in enriched) {
              t.account = accountsByUuids[t.accountUuid];
            }
          }

          return Success(enriched);
        });
  }

  Stream<Result<int>> watchTotalBalance() async* {
    final trace = FirebasePerformance.instance.newTrace(
      'home_balance_calculation',
    );
    await trace.start();

    final wsResult = await requireWorkspace();
    await trace.stop();
    if (wsResult.isFailure) {
      yield Failure(wsResult.errorOrNull!);
      return;
    }
    final ws = wsResult.valueOrNull!;

    yield* _transactionDao.watchByWorkspaceUuid(ws.uuid).map((transactions) {
      final int totalBalance = transactions.fold(
        0,
        (a, t) => a + t.type.sign * t.amount,
      );

      return Success(totalBalance);
    });
  }

  Future<Result<AppError?>> delete(String uuid, {bool enqueue = true}) async {
    logAction('Delete transaction');
    unawaited(_analytics.track(const TransactionDeleted()));

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final existsTransactionResult = await safeRead(
      () => _transactionDao.existsByWorkspaceAndUuid(ws.uuid, uuid),
    );
    if (existsTransactionResult.isFailure) {
      return Failure(existsTransactionResult.errorOrNull!);
    }
    if (existsTransactionResult.valueOrNull != true) {
      return Failure(TransactionNotFound());
    }

    final tfs = await _transactionFundDao.getByTransactionUuids([uuid]);

    final result = await safeWrite(
      () => _transactionDao.softDeleteByUuid(uuid),
    );
    if (result.isFailure) return result;

    if (enqueue) await _enqueue('delete', uuid, tfs);

    return result;
  }

  Future<void> _enqueue(
    String action,
    String txUuid,
    List<TransactionFund> tfs,
  ) async {
    await _syncService.enqueue(
      entityType: 'transactions',
      entityUuid: txUuid,
      action: action,
    );

    for (final tf in tfs) {
      await _syncService.enqueue(
        entityType: 'transactionFunds',
        entityUuid: tf.uuid,
        action: action,
      );
    }
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    ref.read(appStateDaoProvider),
    ref.read(analyticsProvider),
    ref.read(syncServiceProvider),
    ref.read(accountDaoProvider),
    ref.read(fundDaoProvider),
    ref.read(categoryDaoProvider),
    ref.read(categoryRepositoryProvider),
    ref.read(transactionDaoProvider),
    ref.read(transactionFundDaoProvider),
  );
});
