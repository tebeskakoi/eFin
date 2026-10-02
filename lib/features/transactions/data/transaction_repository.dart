import 'package:drift/drift.dart';
import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';
import 'package:efin/data/enricheds/enriched_transaction.dart';
import 'package:efin/data/local/dao/account_dao.dart';
import 'package:efin/data/local/dao/category_dao.dart';
import 'package:efin/data/local/dao/fund_dao.dart';
import 'package:efin/data/local/dao/transaction_dao.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/database_providers.dart';
import 'package:efin/data/local/preferences/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class TransactionRepository extends BaseRepository {
  final TransactionDao _transactionDao;
  final FundDao _fundDao;
  final AccountDao _accountDao;
  final CategoryDao _categoryDao;
  final PreferencesService _prefs;

  TransactionRepository(this._transactionDao, this._fundDao, this._accountDao, this._categoryDao, this._prefs);

  Future<Result<AppError?>> create({
    required TransactionType txType,
    required int amount,
    required Map<String, int> divisionByFunds,
    required DateTime date,
    required String counterparty,
    String? category,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return Failure(NoActiveWorkspace());

    if (amount < 1) return Failure(InvalidTransactionAmount());
    if (amount > 99999999999999) return Failure(TransactionAmountTooLarge());
    if (divisionByFunds.isEmpty) return Failure(EmptyFundDivision());
    if (counterparty.isEmpty) return Failure(EmptyTransactionCounterparty());
    if (category != null && category.isEmpty) return Failure(EmptyTransactionCategory());
    if (category != null && category.length > 50) return Failure(CategoryNameTooLong());

    int sumPercent = 0;
    for (final i in divisionByFunds.values) {
      if (i <= 0 || i > 10000) return Failure(PercentageOutOfRange());
      sumPercent += i;
    }
    if (sumPercent != 10000) return Failure(InvalidTotalPercentage());

    try {
      final bool found = await _fundDao.allExistInWorkspace(
          workspaceUuid,
          divisionByFunds.keys.toList(),
        );
      if (!found) return Failure(FundNotFound());

      final accounts = await _accountDao.getByWorkspaceUuid(workspaceUuid);
      if (accounts.isEmpty) return Failure(DatabaseError());

      CategoriesCompanion? cat;
      if (category != null) {
        final trimmed = category.trim();
        cat = (await _categoryDao.getByWorkspaceUuidAndName(workspaceUuid, trimmed))?.toCompanion(false);
        if (cat == null) {
          cat = CategoriesCompanion.insert(
            uuid: const Uuid().v4(),
            workspaceUuid: workspaceUuid,
            name: trimmed,
          );
          await safeWrite(() => _categoryDao.create(cat!));
        }
      }

      final transaction = TransactionsCompanion.insert(
        uuid: const Uuid().v4(),
        workspaceUuid: workspaceUuid,
        type: txType,
        amount: amount,
        currencyCode: 'RUB',
        counterparty: Value(counterparty),
        date: date,
      );

      final List<TransactionFundsCompanion> transactionFunds = [];
      for (final divisionByFund in divisionByFunds.entries) {
        transactionFunds.add(
          TransactionFundsCompanion.insert(
            uuid: const Uuid().v4(),
            transactionUuid: transaction.uuid.value,
            fundUuid: divisionByFund.key,
            amount: txType.sign * ((amount * divisionByFund.value) ~/ 10000),
          )
        );
      }
      if (cat != null) await safeWrite(() => _categoryDao.create(cat!));
      return await safeWrite(
        () =>
            _transactionDao.createWithFunds(transaction, transactionFunds),
      );
    } catch (e, st) {
      debugPrint('create transaction failed: $e\n$st');
      return Failure(DatabaseError());
    }
  }

  Future<Result<List<Category>>> getCategories({
    int limit = 100,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(NoActiveWorkspace());
    }

    try {
      final categories = await _categoryDao.getByWorkspaceUuid(workspaceUuid);

      return Success(categories);
    } catch (_) {
      return Failure(DatabaseError());
    }
  }

  Future<Result<List<EnrichedTransaction>>> get({
    int limit = 100
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(NoActiveWorkspace());
    }

    try {
      return Success((await _transactionDao.getRecentByWorkspaceUuid(workspaceUuid, limit: limit)).map((t) => EnrichedTransaction(t)).toList());
    } catch (_) {
      return Failure(DatabaseError());
    }
  }

  Future<Result<int>> getTotalBalance() async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(NoActiveWorkspace());
    }

    try {
      int totalBalance = 0;

      final transactions = await _transactionDao.getRecentByWorkspaceUuid(workspaceUuid);
      for (final transaction in transactions) {
        totalBalance += transaction.type.sign * transaction.amount;
      }

      return Success(totalBalance);
    } catch (_) {
      return Failure(DatabaseError());
    }
  }

  Future<void> delete(String uuid) async {
    await _transactionDao.deleteByUuid(uuid);
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    ref.read(transactionDaoProvider),
    ref.read(fundDaoProvider),
    ref.read(accountDaoProvider),
    ref.read(categoryDaoProvider),
    ref.read(preferencesServiceProvider),
  );
});
