import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/data/local/isar_service.dart';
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
  fundNotExist,
  databaseError,
}

class TransactionRepository extends BaseRepository<TransactionError> {
  final IsarService _isarService;
  final PreferencesService _prefs;

  TransactionRepository(this._isarService, this._prefs)
    : super(TransactionError.databaseError);

  Future<TransactionError?> create({
    required TransactionType txType,
    required String fundUuid,
    required int amount,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return TransactionError.emptyActiveWorkspace;

    if (amount < 1) return TransactionError.amountLessZero;
    if (amount > 99999999999999) return TransactionError.amountTooLarge;

    try {
      final fund = await _isarService.getFund(fundUuid: fundUuid);
      if (fund == null || fund.workspaceId != workspaceUuid) return TransactionError.fundNotExist;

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
        ..accountId = accounts.first.uuid
        ..date = now
        ..createdAt = now
        ..updatedAt = now;
      final transactionFunds = [
        TransactionFund()
          ..uuid = const Uuid().v4()
          ..transactionId = transaction.uuid
          ..fundId = fund.uuid
          ..amount = txType == TransactionType.income ? amount : -amount,
      ];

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
