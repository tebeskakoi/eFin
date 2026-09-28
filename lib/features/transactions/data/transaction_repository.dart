import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/result.dart';
import 'package:efin/data/local/isar_service.dart';
import 'package:efin/data/local/models/category.dart' show Category;
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/models/transaction_fund.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

enum TransactionError {
  amountLessZero,
  amountTooLarge,
  emptyActiveWorkspace,
  fundNotFound,
  emptyDivisionByFunds,
  overallPercentNot100,
  percentNotPositive,
  emptyCounterparty,
  emptyCategory,
  categoryTooLarge,
  databaseError,
}

class TransactionRepository extends BaseRepository<TransactionError> {
  final IsarService _isarService;
  final PreferencesService _prefs;

  TransactionRepository(this._isarService, this._prefs)
    : super(TransactionError.databaseError);

  Future<TransactionError?> create({
    required TransactionType txType,
    required int amount,
    required Map<String, int> divisionByFunds,
    required DateTime date,
    required String counterparty,
    String? category,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return TransactionError.emptyActiveWorkspace;

    if (amount < 1) return TransactionError.amountLessZero;
    if (amount > 99999999999999) return TransactionError.amountTooLarge;
    if (divisionByFunds.isEmpty) return TransactionError.emptyDivisionByFunds;
    if (counterparty.isEmpty) return TransactionError.emptyCounterparty;
    if (category != null && category.isEmpty) return TransactionError.emptyCategory;
    if (category != null && category.length > 50) return TransactionError.categoryTooLarge;

    int sumPercent = 0;
    for (final i in divisionByFunds.values) {
      if (i <= 0) return TransactionError.percentNotPositive;
      sumPercent += i;
    }
    if (sumPercent != 10000) return TransactionError.overallPercentNot100;

    try {
      final List<Fund> found = await _isarService.getFunds(
          workspaceId: workspaceUuid,
          fundUuids: divisionByFunds.keys.toList(),
        );
      if (found.length != divisionByFunds.length) return TransactionError.fundNotFound;

      final accounts = await _isarService.getAccounts(
        workspaceId: workspaceUuid,
      );
      if (accounts.isEmpty) return TransactionError.databaseError;

      final now = DateTime.now();

      Category? cat;
      if (category != null) {
        final trimmed = category.trim();
        cat = await _isarService.getCategory(workspaceUuid, trimmed);
        if (cat == null) {
          cat = Category()
            ..uuid = const Uuid().v4()
            ..workspaceId = workspaceUuid
            ..name = trimmed
            ..createdAt = now
            ..updatedAt = now;
          await safeWrite(() => _isarService.putCategory(cat!));
        }
      }

      final transaction = Transaction()
        ..uuid = const Uuid().v4()
        ..workspaceId = workspaceUuid
        ..type = txType
        ..amount = amount
        ..currencyCode = 'RUB'
        ..counterparty = counterparty
        ..accountId = accounts.first.uuid
        ..categoryId = cat?.uuid
        ..date = date
        ..createdAt = now
        ..updatedAt = now;

      final List<TransactionFund> transactionFunds = [];
      for (final divisionByFund in divisionByFunds.entries) {
        transactionFunds.add(
          TransactionFund()
            ..uuid = const Uuid().v4()
            ..transactionId = transaction.uuid
            ..fundId = divisionByFund.key
            ..amount = (txType == TransactionType.expense ? -1 : 1) * ((amount * divisionByFund.value) ~/ 10000)
        );
      }
      if (cat != null) await safeWrite(() => _isarService.putCategory(cat!..updatedAt = now));
      return await safeWrite(
        () =>
            _isarService.putTransactionWithFunds(transaction, transactionFunds),
      );
    } catch (e, st) {
      debugPrint('create transaction failed: $e\n$st');
      return databaseError;
    }
  }

  Future<Result<List<Category>>> getCategories({
    int limit = 100,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(TransactionError.emptyActiveWorkspace);
    }

    try {
      final categories = await _isarService.getCategories(workspaceUuid, limit: limit);

      return Success(categories);
    } catch (_) {
      return Failure(databaseError);
    }
  }

  Future<Result<List<Transaction>>> get({
    int? limit = 100,
    TransactionEnrich enrinch = TransactionEnrich.none,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(TransactionError.emptyActiveWorkspace);
    }

    try {
      return Success(await _isarService.getTransactions(workspaceUuid, limit: limit, enrich: enrinch));
    } catch (_) {
      return Failure(databaseError);
    }
  }

  Future<Result<int>> getTotalBalance() async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(TransactionError.emptyActiveWorkspace);
    }

    try {
      int totalBalance = 0;

      final transactions = await _isarService.getTransactions(workspaceUuid);
      for (final transaction in transactions) {
        totalBalance += (transaction.type == TransactionType.expense ? -1 : 1) * transaction.amount;
      }

      return Success(totalBalance);
    } catch (_) {
      return Failure(databaseError);
    }
  }

  Future<void> delete(String uuid) async {
    await _isarService.deleteTransaction(uuid);
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});
