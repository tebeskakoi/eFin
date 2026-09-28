import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/data/local/isar_service.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/models/transaction_fund.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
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
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return TransactionError.emptyActiveWorkspace;

    if (amount < 1) return TransactionError.amountLessZero;
    if (amount > 99999999999999) return TransactionError.amountTooLarge;
    if (divisionByFunds.isEmpty) return TransactionError.emptyDivisionByFunds;
    if (counterparty.isEmpty) return TransactionError.emptyCounterparty;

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
      final transaction = Transaction()
        ..uuid = const Uuid().v4()
        ..workspaceId = workspaceUuid
        ..type = txType
        ..amount = amount
        ..currencyCode = 'RUB'
        ..counterparty = counterparty
        ..accountId = accounts.first.uuid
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

      return await safeWrite(
        () =>
            _isarService.putTransactionWithFunds(transaction, transactionFunds),
      );
    } catch (_) {
      return databaseError;
    }
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});
