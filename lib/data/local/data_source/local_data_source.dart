import 'package:efin/data/local/data_source/account_data_source.dart';
import 'package:efin/data/local/data_source/category_data_source.dart';
import 'package:efin/data/local/data_source/fund_data_source.dart';
import 'package:efin/data/local/data_source/transaction_data_source.dart';
import 'package:efin/data/local/data_source/user_data_source.dart';
import 'package:efin/data/local/data_source/workspace_data_source.dart';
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

abstract base class LocalDataSourceBase {
  late final Isar isar;
  Future<void>? _initialization;

  Future<void> init() => _initialization ??= _initialize();

  Future<void> _initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open([
      UserSchema,
      WorkspaceSchema,
      AccountSchema,
      FundSchema,
      TransactionSchema,
      TransactionFundSchema,
      CategorySchema,
    ], directory: dir.path);
  }

  Future<void> write<T>(Future<T> Function() action) async {
    await isar.writeTxn(action);
  }
}

final class LocalDataSource extends LocalDataSourceBase
  with
    UserDataSource,
    WorkspaceDataSource,
    AccountDataSource,
    FundDataSource,
    CategoryDataSource,
    TransactionDataSource {}

final isarServiceProvider = Provider<LocalDataSource>((ref) => LocalDataSource());
