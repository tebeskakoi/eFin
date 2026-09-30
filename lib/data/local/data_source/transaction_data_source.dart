import 'package:efin/data/local/enrichment/transaction_enrich.dart';
import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/category.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/data/local/models/transaction.dart';
import 'package:efin/data/local/models/transaction_fund.dart';
import 'package:isar/isar.dart';

base mixin TransactionDataSource on LocalDataSourceBase {
  Future<void> putTransactionWithFunds(
    Transaction transaction,
    List<TransactionFund> transactionFunds,
  ) async {
    await init();
    await write(() async {
      await isar.transactions.put(transaction);
      await isar.transactionFunds.putAll(transactionFunds);
    });
  }

  Future<List<Transaction>> getTransactionsByWorkspace(
    String workspaceId, {
    TransactionEnrich enrich = TransactionEnrich.none,
    int? limit,
  }) async {
    await init();

    final base = isar.transactions.where().workspaceIdEqualTo(workspaceId).sortByDateDesc();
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

  Future<List<TransactionFund>> getTransactionsFundsByFunds(
    List<String> fundUuids,
  ) async {
    await init();

    if (fundUuids.isEmpty) return [];

    return isar.transactionFunds
        .where()
        .anyOf(fundUuids, (q, fundUuid) => q.fundIdEqualTo(fundUuid))
        .findAll();
  }

  Future<int> deleteTransaction(String uuid) async {
    await init();

    await write(() async {
      await isar.transactionFunds
          .where()
          .transactionIdEqualTo(uuid)
          .deleteAll();

      return await isar.transactions
          .where()
          .uuidEqualTo(uuid)
          .deleteAll();
    });
    return 0;
  }

  Future<void> _fillCategoryNames(List<Transaction> transactions) async {
    await init();

    final categoryUuids = transactions
        .map((t) => t.categoryId)
        .whereType<String>()
        .toSet()
        .toList();
    if (categoryUuids.isEmpty) return;

    final categories = await isar.categorys
        .where()
        .anyOf(categoryUuids, (q, categoryUuid) => q.uuidEqualTo(categoryUuid))
        .findAll();

    final categoryNameById = {for (final c in categories) c.uuid: c.name};

    for (final tx in transactions) {
      tx.categoryName = categoryNameById[tx.categoryId];
    }
  }

  Future<void> _fillFundsNames(List<Transaction> transactions) async {
    await init();

    final transactionUuids = transactions.map((t) => t.uuid).toList();

    final links = await isar.transactionFunds
        .where()
        .anyOf(transactionUuids, (q, transactionUuid) => q.transactionIdEqualTo(transactionUuid))
        .findAll();
    if (links.isEmpty) return;

    final fundUuids = links.map((l) => l.fundId).toSet().toList();
    final funds = await isar.funds
        .where()
        .anyOf(fundUuids, (q, fundUuid) => q.uuidEqualTo(fundUuid))
        .findAll();

    final fundNameByUuid = {for (final f in funds) f.uuid: f.name};

    final fundNamesByTransactionUuid = <String, List<String>>{};
    for (final link in links) {
      final fundName = fundNameByUuid[link.fundId];
      if (fundName == null) continue;
      fundNamesByTransactionUuid.putIfAbsent(link.transactionId, () => []).add(fundName);
    }

    for (final tx in transactions) {
      tx.fundsName = fundNamesByTransactionUuid[tx.uuid];
    }
  }
}
