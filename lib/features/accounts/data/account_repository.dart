import 'package:efin/core/enums/account_type.dart';
import 'package:efin/data/local/isar_service.dart';
import 'package:efin/data/local/models/account.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

enum AccountError { emptyActiveWorkspace, databaseError }

class AccountRepository extends BaseRepository<AccountError> {
  final IsarService _isarService;
  final PreferencesService _prefs;

  AccountRepository(this._isarService, this._prefs)
    : super(AccountError.databaseError);

  Future<AccountError?> create() async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return AccountError.emptyActiveWorkspace;

    return safeWrite(() async {
      final now = DateTime.now();
      await _isarService.putAccount(
        Account()
          ..uuid = const Uuid().v4()
          ..workspaceId = workspaceUuid
          ..type = AccountType.debit
          ..name = "Основной счёт"
          ..currencyCode = "RUB"
          ..createdAt = now
          ..updatedAt = now,
      );
    });
  }
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});
