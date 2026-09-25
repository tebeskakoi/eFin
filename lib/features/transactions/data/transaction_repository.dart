import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/models/transaction_fund.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/local/isar_service.dart';

enum TransactionError {
  amountLessZero,
  amountTooLarge,
  emptyActiveWorkspace,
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
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return TransactionError.emptyActiveWorkspace;

    if (amount < 1) return TransactionError.amountLessZero;
    if (amount > 99999999999999) return TransactionError.amountTooLarge;

    final funds = await _isarService.getFunds(workspaceId: workspaceUuid);
    if (funds.isEmpty) return TransactionError.databaseError;
    final accounts = await _isarService.getAccounts(workspaceId: workspaceUuid);
    if (accounts.isEmpty) return TransactionError.databaseError;

    final now = DateTime.now();
    final tx = Transaction()
        ..uuid = const Uuid().v4()
        ..workspaceId = workspaceUuid
        ..type = txType
        ..amount = amount
        ..currencyCode = "RUB"
        ..accountId = accounts[0].uuid
        ..date = now
        ..createdAt = now
        ..updatedAt = now;
    final tfs = [TransactionFund()
        ..uuid = const Uuid().v4()
        ..transactionId = tx.uuid
        ..fundId = funds[0].uuid
        ..amount = 0];

    return safeWrite(() async {
      await _isarService.putTransactionWithFunds(tx, tfs);
    });
  }
}

// ─── Провайдер ─────────────────────────────────────

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});