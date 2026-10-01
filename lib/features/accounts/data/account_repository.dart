import 'package:efin/core/enums/account_type.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/data/local/dao/account_dao.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/database_providers.dart';
import 'package:efin/data/local/preferences/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class AccountRepository extends BaseRepository {
  final AccountDao _dao;
  final PreferencesService _prefs;

  AccountRepository(this._dao, this._prefs);

  Future<AppError?> create() async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return NoActiveWorkspace();

    return safeWrite(() async {
      final now = DateTime.now();
      await _dao.createAccount(
        AccountsCompanion.insert(
          uuid: const Uuid().v4(),
          workspaceId: workspaceUuid,
          type: AccountType.debit,
          name: "Основной счёт",
          currencyCode: "RUB",
          createdAt: now,
          updatedAt: now
        )
      );
    });
  }
}

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(
    ref.read(accountDaoProvider),
    ref.read(preferencesServiceProvider),
  );
});
