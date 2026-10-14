import 'package:drift/drift.dart';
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
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/onboarding/data/workspace_initializer.dart';
import 'package:fintuck/features/transactions/domain/transaction_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

enum TransactionField { categoryName, fundsName }

class TransactionRepository extends BaseRepository {
  TransactionRepository(
    this._transactionDao,
    this._fundDao,
    this._accountDao,
    this._categoryDao,
    this._transactionFundDao,
  );

  final TransactionDao _transactionDao;
  final FundDao _fundDao;
  final AccountDao _accountDao;
  final CategoryDao _categoryDao;
  final TransactionFundDao _transactionFundDao;

  Future<String> _getWorkspaceUuid() async =>
      (await WorkspaceInitializer.I.ensureWorkspace()).uuid;

  Future<Result<AppError?>> create({
    required TransactionType transactionType,
    required int amount,
    required Map<String, int> divisionByFunds,
    String? counterparty,
    String? category,
    DateTime? date,
  }) async {
    final workspaceUuid = await _getWorkspaceUuid();
    final trimmedCounterparty = counterparty?.trim();
    final trimmedCategory = category?.trim();

    if (amount <= TransactionConstants.minAmount) {
      return Failure(InvalidTransactionAmount());
    }
    if (amount > TransactionConstants.maxAmount) {
      return Failure(TransactionAmountTooLarge());
    }
    if (divisionByFunds.isEmpty) return Failure(EmptyFundDivision());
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
        trimmedCategory.length > TransactionConstants.maxCategoryLength) {
      return Failure(CategoryNameTooLong());
    }
    for (final divisionByFund in divisionByFunds.entries) {
      if (divisionByFund.value < FundConstants.minPercent ||
          divisionByFund.value > FundConstants.maxPercent) {
        return Failure(PercentageOutOfRange());
      }
    }
    if (divisionByFunds.values.fold(0, (a, b) => a + b) !=
        FundConstants.totalPercent) {
      return Failure(InvalidTotalPercentage());
    }

    final fundsCheck = await safeRead(
      () async => Success(
        await _fundDao.allExistInWorkspace(
          workspaceUuid,
          divisionByFunds.keys.toList(),
        ),
      ),
    );
    if (fundsCheck.isFailure) return Failure(fundsCheck.errorOrNull!);
    if (fundsCheck.valueOrNull != true) return Failure(FundNotFound());

    final accountsFetch = await safeRead(
      () async => Success(await _accountDao.getByWorkspaceUuid(workspaceUuid)),
    );
    if (accountsFetch.isFailure) return Failure(accountsFetch.errorOrNull!);
    if (accountsFetch.valueOrNull!.isEmpty) return Failure(AccountNotFound());
    final account = accountsFetch.valueOrNull!.first;

    final newTransaction = TransactionsCompanion.insert(
      uuid: const Uuid().v4(),
      workspaceUuid: workspaceUuid,
      type: transactionType,
      amount: amount,
      currencyCode: account.currencyCode,
      date: date ?? DateTime.now(),
      accountUuid: Value(account.uuid),
      counterparty: Value(trimmedCounterparty),
    );

    final entries = divisionByFunds.entries.toList();
    final transactionFunds = <TransactionFundsCompanion>[];
    var distributed = 0;

    for (var i = 0; i < entries.length; i++) {
      final fundUuid = entries[i].key;
      final percent = entries[i].value;
      final isLast = i == entries.length - 1;
      final fundAmount = isLast
          ? amount - distributed
          : (amount * percent / FundConstants.totalPercent).round();

      if (fundAmount == 0) continue;

      transactionFunds.add(
        TransactionFundsCompanion.insert(
          uuid: const Uuid().v4(),
          workspaceUuid: workspaceUuid,
          transactionUuid: newTransaction.uuid.value,
          fundUuid: fundUuid,
          amount: transactionType.sign * fundAmount,
        ),
      );
      distributed += fundAmount;
    }

    if (trimmedCategory == null) {
      return safeWrite(
        () => _transactionDao.createWithFunds(newTransaction, transactionFunds),
      );
    }

    final categoryResult = await safeRead(
      () async => Success(
        await _categoryDao.getByWorkspaceUuidAndName(
          workspaceUuid,
          trimmedCategory,
        ),
      ),
    );
    if (categoryResult.isFailure) return Failure(categoryResult.errorOrNull!);
    final categoryData = categoryResult.valueOrNull;
    if (categoryData != null) {
      return safeWrite(
        () => _transactionDao.createWithFunds(
          newTransaction.copyWith(categoryUuid: Value(categoryData.uuid)),
          transactionFunds,
        ),
      );
    }
    final newCategory = CategoriesCompanion.insert(
      uuid: const Uuid().v4(),
      workspaceUuid: workspaceUuid,
      name: trimmedCategory,
    );

    return await safeWrite(() {
      return _transactionDao.createWithFundsAndCategory(
        newTransaction.copyWith(categoryUuid: Value(newCategory.uuid.value)),
        transactionFunds,
        newCategory,
      );
    });
  }

  Stream<Result<List<EnrichedTransaction>>> watchAll({
    int limit = TransactionConstants.defaultLimit,
    int? offset,
    List<TransactionField> fields = const [],
  }) async* {
    final workspaceUuid = await _getWorkspaceUuid();

    if (limit < 1) {
      yield Failure(InvalidLimit());
      return;
    }
    if (offset != null && offset < 0) {
      yield Failure(InvalidOffset());
      return;
    }

    yield* _transactionDao
        .watchRecentByWorkspaceUuid(workspaceUuid, limit: limit, offset: offset)
        .asyncMap((transactions) async {
          final enriched = transactions.map(EnrichedTransaction.new).toList();

          final needCategory = fields.contains(TransactionField.categoryName);
          final needFunds = fields.contains(TransactionField.fundsName);

          if (enriched.isEmpty || !needCategory && !needFunds) {
            return Success(enriched);
          }

          final transactionUuids = enriched.map((t) => t.uuid).toList();
          final futures = <Future>[];

          if (needCategory) {
            futures.add(
              safeRead(
                () async => Success(
                  await _categoryDao.getByUuids(
                    enriched
                        .map((t) => t.categoryUuid)
                        .whereType<String>()
                        .toSet()
                        .toList(),
                  ),
                ),
              ),
            );
          }

          if (needFunds) {
            futures.add(
              safeRead(
                () async => Success(
                  await _transactionFundDao.getByTransactionUuids(
                    transactionUuids,
                  ),
                ),
              ),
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
              () async => Success(await _fundDao.getByUuids(fundUuids)),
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

          return Success(enriched);
        });
  }

  Stream<Result<int>> watchTotalBalance() async* {
    final workspaceUuid = await _getWorkspaceUuid();

    yield* _transactionDao.watchAllByWorkspaceUuid(workspaceUuid).map((
      transactions,
    ) {
      final int totalBalance = transactions.fold(
        0,
        (a, t) => a + t.type.sign * t.amount,
      );

      return Success(totalBalance);
    });
  }

  Future<Result<AppError?>> delete(String uuid) async {
    final workspaceUuid = await _getWorkspaceUuid();

    final existsTransactionResult = await safeRead(
      () async => Success(
        await _transactionDao.existsByWorkspaceAndUuid(workspaceUuid, uuid),
      ),
    );
    if (existsTransactionResult.isFailure) {
      return Failure(existsTransactionResult.errorOrNull!);
    }
    if (existsTransactionResult.valueOrNull != true) {
      return Failure(TransactionNotFound());
    }

    return await safeWrite(
      () async => Success(await _transactionDao.softDeleteByUuid(uuid)),
    );
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    ref.read(transactionDaoProvider),
    ref.read(fundDaoProvider),
    ref.read(accountDaoProvider),
    ref.read(categoryDaoProvider),
    ref.read(transactionFundDaoProvider),
  );
});
