import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';
import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/category.dart' show Category;
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/models/transaction_fund.dart';
import 'package:efin/data/local/preferences/preferences_service.dart';
import 'package:efin/data/local/enrichment/transaction_enrich.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class TransactionRepository extends BaseRepository {
  final LocalDataSource _isarService;
  final PreferencesService _prefs;

  TransactionRepository(this._isarService, this._prefs);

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
      final bool found = await _isarService.hasAllFundsByWorkspaceAndUuids(
          workspaceUuid,
          divisionByFunds.keys.toList(),
        );
      if (!found) return FundNotFound();

      final accounts = await _isarService.getAccountsByWorkspace(workspaceUuid);
      if (accounts.isEmpty) return DatabaseError();

      final now = DateTime.now();

      Category? cat;
      if (category != null) {
        final trimmed = category.trim();
        cat = await _isarService.getCategoryByWorkspaceAndName(workspaceUuid, trimmed);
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
            ..amount = txType.sign * ((amount * divisionByFund.value) ~/ 10000)
            ..createdAt = now
            ..updatedAt = now
        );
      }
      if (cat != null) await safeWrite(() => _isarService.putCategory(cat!..updatedAt = now));
      return await safeWrite(
        () =>
            _isarService.putTransactionWithFunds(transaction, transactionFunds),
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
      final categories = await _isarService.getCategoriesByWorkspace(workspaceUuid, limit: limit);

      return Success(categories);
    } catch (_) {
      return Failure(DatabaseError());
    }
  }

  Future<Result<List<Transaction>>> get({
    int? limit = 100,
    TransactionEnrich enrinch = TransactionEnrich.none,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(NoActiveWorkspace());
    }

    try {
      return Success(await _isarService.getTransactionsByWorkspace(workspaceUuid, limit: limit, enrich: enrinch));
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

      final transactions = await _isarService.getTransactionsByWorkspace(workspaceUuid);
      for (final transaction in transactions) {
        totalBalance += transaction.type.sign * transaction.amount;
      }

      return Success(totalBalance);
    } catch (_) {
      return Failure(DatabaseError());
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
