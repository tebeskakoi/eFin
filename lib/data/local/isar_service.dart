import 'package:efin/data/local/models/account.dart';
import 'package:efin/data/local/models/category.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/models/transaction_fund.dart';
import 'package:efin/data/local/models/user.dart';
import 'package:efin/data/local/models/workspace.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class IsarService {
  late final Isar _isar;
  Future<void>? _initialization;

  /// Opens the local database once and shares that initialization work.
  Future<void> init() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open([
      UserSchema,
      WorkspaceSchema,
      AccountSchema,
      FundSchema,
      TransactionSchema,
      TransactionFundSchema,
      CategorySchema,
    ], directory: dir.path);
  }

  Future<void> _write<T>(Future<T> Function() action) async {
    await _isar.writeTxn(action);
  }

  Future<void> putUser(User user) async {
    await _write(() => _isar.users.put(user));
  }

  Future<User?> getUser(int id) async {
    return _isar.users.get(id);
  }

  Future<void> putWorkspace(Workspace workspace) async {
    await _write(() => _isar.workspaces.put(workspace));
  }

  Future<Workspace?> getWorkspaceByUUID(String uuid) async {
    return _isar.workspaces.where().uuidEqualTo(uuid).findFirst();
  }

  Future<void> putAccount(Account account) async {
    await _write(() => _isar.accounts.put(account));
  }

  Future<List<Account>> getAccounts({String? workspaceId}) async {
    final query = _isar.accounts.where();
    final filteredQuery = workspaceId != null
        ? query.workspaceIdEqualTo(workspaceId)
        : query;
    return filteredQuery.findAll();
  }

  Future<void> putFund(Fund fund) async {
    await _write(() => _isar.funds.put(fund));
  }

  Future<void> putFunds(List<Fund> funds) async {
    await _write(() => _isar.funds.putAll(funds));
  }

  Future<List<Fund>> getFunds({
    required String workspaceId,
    List<String>? fundUuids,
    bool isArchived = false,
  }) async {
    if (fundUuids != null && fundUuids.isEmpty) return [];

    var base = _isar.funds.where().workspaceIdEqualTo(workspaceId).filter();

    if (fundUuids != null) {
      base = base.anyOf(fundUuids, (q, uuid) => q.uuidEqualTo(uuid));
    }

    if (isArchived) {
      return base
          .archivedAtIsNotNull()
          .sortByCreatedAtDesc()
          .findAll();
    }

    return base.archivedAtIsNull().sortByCreatedAtDesc().findAll();
  }

  Future<Fund?> getFund({
    required String fundUuid,
  }) async {
    return _isar.funds.getByUuid(fundUuid);
  }

  Future<void> putTransactionWithFunds(
    Transaction transaction,
    List<TransactionFund> transactionFunds,
  ) async {
    await _write(() async {
      await _isar.transactions.put(transaction);
      await _isar.transactionFunds.putAll(transactionFunds);
    });
  }

  Future<List<Transaction>> getTransactions(
    String workspaceId, {
    int? limit,
    TransactionEnrich enrich = TransactionEnrich.none,
  }) async {
    final base = _isar.transactions.where().workspaceIdEqualTo(workspaceId).sortByDateDesc();
    if (limit != null) base.limit(limit);
    final transactions = await base.findAll();

    if (transactions.isEmpty) return transactions;

    if (enrich.categoryName) {
      await _fillCategoryNames(transactions);
    }
    if (enrich.fundsName) {
      await _fillFundsNames(transactions);
    }

    return transactions;
  }

  Future<void> _fillCategoryNames(List<Transaction> transactions) async {
    final ids = transactions
        .map((t) => t.categoryId)
        .whereType<String>()
        .toSet()
        .toList();
    if (ids.isEmpty) return;

    final categories = await _isar.categorys
        .where()
        .anyOf(ids, (q, uuid) => q.uuidEqualTo(uuid))
        .findAll();

    final nameById = {for (final c in categories) c.uuid: c.name};

    for (final t in transactions) {
      t.categoryName = nameById[t.categoryId];
    }
  }

  Future<void> _fillFundsNames(List<Transaction> transactions) async {
  final txIds = transactions.map((t) => t.uuid).toList();

  // 1. Все связи транзакция → фонд одной пачкой
  final links = await _isar.transactionFunds
      .where()
      .anyOf(txIds, (q, id) => q.transactionIdEqualTo(id))
      .findAll();

  if (links.isEmpty) return;

  // 2. Все нужные фонды одной пачкой
  final fundIds = links.map((l) => l.fundId).toSet().toList();
    final funds = await _isar.funds
        .where()
        .anyOf(fundIds, (q, id) => q.uuidEqualTo(id))
        .findAll();

    final nameByFundId = {for (final f in funds) f.uuid: f.name};

    // 3. Собираем имена по transactionId
    final namesByTxId = <String, List<String>>{};
    for (final link in links) {
      final name = nameByFundId[link.fundId];
      if (name == null) continue;
      namesByTxId.putIfAbsent(link.transactionId, () => []).add(name);
    }

    for (final t in transactions) {
      t.fundsName = namesByTxId[t.uuid];
    }
  }

  Future<List<TransactionFund>> getTransactionFunds(
    List<String> fundIds,
  ) async {
    if (fundIds.isEmpty) return [];

    return _isar.transactionFunds
        .where()
        .anyOf(fundIds, (q, id) => q.fundIdEqualTo(id))
        .findAll();
  }

  Future<void> putCategory(Category category) async {
    await _write(() async {
      await _isar.categorys.put(category);
    });
  }

  Future<Category?> getCategory(String workspaceId, String name) async {
    return _isar.categorys.where().workspaceIdNameEqualTo(workspaceId, name).findFirst();
  }

  Future<List<Category>> getCategories(String workspaceId, {
    int limit = 100,
  }) async {
    return _isar.categorys.where().workspaceIdEqualToAnyName(workspaceId).sortByUpdatedAtDesc().limit(limit).findAll();
  }

  Future<void> deleteTransaction(String uuid) async {
    await _write(() async {
      // Удаляем связи с фондами
      await _isar.transactionFunds
          .filter()
          .transactionIdEqualTo(uuid)
          .deleteAll();

      // Удаляем саму транзакцию
      await _isar.transactions
          .filter()
          .uuidEqualTo(uuid)
          .deleteAll();
    });
  }
}

class TransactionEnrich {
  final bool categoryName;
  final bool fundsName;

  const TransactionEnrich({
    this.categoryName = false,
    this.fundsName = false,
  });

  static const none = TransactionEnrich();
  static const full = TransactionEnrich(categoryName: true, fundsName: true);
}

final isarServiceProvider = Provider<IsarService>((ref) => IsarService());
