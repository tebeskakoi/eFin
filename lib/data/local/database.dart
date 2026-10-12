import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:efin/data/local/daos/account_dao.dart';
import 'package:efin/data/local/daos/app_state_dao.dart';
import 'package:efin/data/local/daos/category_dao.dart';
import 'package:efin/data/local/daos/fund_dao.dart';
import 'package:efin/data/local/daos/transaction_dao.dart';
import 'package:efin/data/local/daos/transaction_fund_dao.dart';
import 'package:efin/data/local/daos/user_dao.dart';
import 'package:efin/data/local/daos/workspace_dao.dart';
import 'package:efin/data/local/tables/account_table.dart';
import 'package:efin/data/local/tables/app_state_table.dart';
import 'package:efin/data/local/tables/category_table.dart';
import 'package:efin/data/local/tables/fund_table.dart';
import 'package:efin/data/local/tables/transaction_fund_table.dart';
import 'package:efin/data/local/tables/transaction_table.dart';
import 'package:efin/data/local/tables/user_table.dart';
import 'package:efin/data/local/tables/workspace_table.dart';
import 'package:efin/core/enums/account_type.dart';
import 'package:efin/core/enums/transaction_type.dart';
import 'package:efin/core/enums/user_first_day_of_week.dart';
import 'package:efin/core/enums/user_time_format.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Users, Workspaces, Accounts, Funds,
    Categories, Transactions, TransactionFunds,
    AppState
  ],
  daos: [
    UserDao, WorkspaceDao, AccountDao, FundDao,
    CategoryDao, TransactionDao, TransactionFundDao,
    AppStateDao
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'efin_db'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
