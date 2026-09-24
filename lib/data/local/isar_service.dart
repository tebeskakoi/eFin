// lib/data/local/isar_service.dart
import 'package:efin/data/local/models/account.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/models/transaction_fund.dart';
import 'package:efin/data/local/models/user.dart';
import 'package:efin/data/local/models/workspace.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'models/fund.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class IsarService {
  late final Isar _isar;

  Future<void> init() async {
    // Получаем папку для хранения данных приложения
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [UserSchema, WorkspaceSchema, AccountSchema, FundSchema, TransactionSchema, TransactionFundSchema],
      directory: dir.path,
    );
  }

  // --- CRUD операции для Пользователя ---

  // Создать или обновить пользователя
  Future<void> putUser(User user) async {
    await _isar.writeTxn(() async {
      await _isar.users.put(user);
    });
  }

  // Получить пользователя по id
  Future<User?> getUser(int id) async {
    return _isar.users.get(id);
  }

  // --- CRUD операции для Пространства ---

  // Создать или обновить пространство
  Future<void> putWorkspace(Workspace workspace) async {
    await _isar.writeTxn(() async {
      await _isar.workspaces.put(workspace);
    });
  }

  // Получить пространство по uuid
  Future<Workspace?> getWorkspaceByUUID(String uuid) async {
    return _isar.workspaces.where().uuidEqualTo(uuid).findFirst();
  }

  // --- CRUD операции для Счёта ---

  // Создать или обновить счёт
  Future<void> putAccount(Account account) async {
    await _isar.writeTxn(() async {
      await _isar.accounts.put(account);
    });
  }

  // Получить список всех счетов
  Future<List<Account>> getAccounts({ String? workspaceId, }) async {
    final query = _isar.accounts.where();

    final filtered = workspaceId != null
        ? query.workspaceIdEqualTo(workspaceId)
        : query;

    return filtered.findAll();
  }

  // --- CRUD операции для Фонда ---

  // Создать или обновить фонд
  Future<void> putFund(Fund fund) async {
    await _isar.writeTxn(() async {
      await _isar.funds.put(fund);
    });
  }

  // Создать или обновить несколько фондов
  Future<void> putFunds(List<Fund> funds) async {
    await _isar.writeTxn(() async {
      await _isar.funds.putAll(funds);
    });
  }

  // Получить список всех фондов
  Future<List<Fund>> getFunds({
    required String workspaceId,
    bool isArchived = false,
  }) async {
    final base = _isar.funds.where().workspaceIdEqualTo(workspaceId);

    if (isArchived) {
      return base
          .filter()
          .archivedAtIsNotNull()
          .sortByCreatedAtDesc()
          .findAll();
    }

    return base
        .filter()
        .archivedAtIsNull()
        .sortByCreatedAtDesc()
        .findAll();
  }

  // --- CRUD операции для Транзакции ---

  // Создать или обновить транзакцию и связки транзакций с фондами
  Future<void> putTransactionWithFunds(Transaction transaction, List<TransactionFund> transactionFund) async {
    await _isar.writeTxn(() async {
      await _isar.transactions.put(transaction);
      await _isar.transactionFunds.putAll(transactionFund);
    });
  }
}

final isarServiceProvider = Provider<IsarService>((ref) => IsarService());