import 'package:drift/drift.dart';
import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';
import 'package:efin/data/abc/enriched_transaction.dart';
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

  Future<AppError?> create({
    required TransactionType txType,
    required int amount,
    required Map<String, int> divisionByFunds,
    required DateTime date,
    required String counterparty,
    String? category,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return NoActiveWorkspace();

    if (amount < 1) return InvalidTransactionAmount();
    if (amount > 99999999999999) return TransactionAmountTooLarge();
    if (divisionByFunds.isEmpty) return EmptyFundDivision();
    if (counterparty.isEmpty) return EmptyTransactionCounterparty();
    if (category != null && category.isEmpty) return EmptyTransactionCategory();
    if (category != null && category.length > 50) return CategoryNameTooLong();

    int sumPercent = 0;
    for (final i in divisionByFunds.values) {
      if (i <= 0 || i > 10000) return PercentageOutOfRange();
      sumPercent += i;
    }
    if (sumPercent != 10000) return InvalidTotalPercentage();

    try {
      final bool found = await _fundDao.hasAllFundsByWorkspaceAndUuids(
          workspaceUuid,
          divisionByFunds.keys.toList(),
        );
      if (!found) return FundNotFound();

      final accounts = await _accountDao.getAccountsByWorkspace(workspaceUuid);
      if (accounts.isEmpty) return DatabaseError();

      final now = DateTime.now();

      CategoriesCompanion? cat;
      if (category != null) {
        final trimmed = category.trim();
        cat = (await _categoryDao.getCategoryByWorkspaceAndName(workspaceUuid, trimmed))?.toCompanion(false);
        if (cat == null) {
          cat = CategoriesCompanion.insert(
            uuid: const Uuid().v4(),
            workspaceId: workspaceUuid,
            name: trimmed,
            createdAt: now,
            updatedAt: now,
          );
          await safeWrite(() => _categoryDao.createCategory(cat!));
        }
      }

      final transaction = TransactionsCompanion.insert(
        uuid: const Uuid().v4(),
        workspaceId: workspaceUuid,
        type: txType,
        amount: amount,
        currencyCode: 'RUB',
        counterparty: Value(counterparty),
        date: date,
        createdAt: now,
        updatedAt: now
      );

      final List<TransactionFundsCompanion> transactionFunds = [];
      for (final divisionByFund in divisionByFunds.entries) {
        transactionFunds.add(
          TransactionFundsCompanion.insert(
            uuid: const Uuid().v4(),
            transactionId: transaction.uuid.value,
            fundId: divisionByFund.key,
            amount: txType.sign * ((amount * divisionByFund.value) ~/ 10000),
            createdAt: now,
            updatedAt: now
          )
        );
      }
      if (cat != null) await safeWrite(() => _categoryDao.createCategory(cat!));
      return await safeWrite(
        () =>
            _transactionDao.createTransactionWithFunds(transaction, transactionFunds),
      );
    } catch (e, st) {
      debugPrint('create transaction failed: $e\n$st');
      return DatabaseError();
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
      final categories = await _categoryDao.getCategoriesByWorkspace(workspaceUuid);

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
      return Success((await _transactionDao.getTransactionsByWorkspace(workspaceUuid, limit: limit)).map((t) => EnrichedTransaction(transaction: t)).toList());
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

      final transactions = await _transactionDao.getTransactionsByWorkspace(workspaceUuid);
      for (final transaction in transactions) {
        totalBalance += transaction.type.sign * transaction.amount;
      }

      return Success(totalBalance);
    } catch (_) {
      return Failure(DatabaseError());
    }
  }

  Future<void> delete(String uuid) async {
    await _transactionDao.deleteTransaction(uuid);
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
