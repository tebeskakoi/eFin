import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:fintuck/core/enums/account_type.dart';
import 'package:fintuck/core/enums/transaction_type.dart';
import 'package:fintuck/core/enums/user_first_day_of_week.dart';
import 'package:fintuck/core/enums/user_time_format.dart';
import 'package:fintuck/data/local/daos/account_dao.dart';
import 'package:fintuck/data/local/daos/app_state_dao.dart';
import 'package:fintuck/data/local/daos/category_dao.dart';
import 'package:fintuck/data/local/daos/fund_dao.dart';
import 'package:fintuck/data/local/daos/pending_operation_dao.dart';
import 'package:fintuck/data/local/daos/statistics_dao.dart';
import 'package:fintuck/data/local/daos/transaction_dao.dart';
import 'package:fintuck/data/local/daos/transaction_fund_dao.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/daos/workspace_dao.dart';
import 'package:fintuck/data/local/tables/account_table.dart';
import 'package:fintuck/data/local/tables/app_state_table.dart';
import 'package:fintuck/data/local/tables/category_table.dart';
import 'package:fintuck/data/local/tables/fund_table.dart';
import 'package:fintuck/data/local/tables/pending_operation_table.dart';
import 'package:fintuck/data/local/tables/transaction_fund_table.dart';
import 'package:fintuck/data/local/tables/transaction_table.dart';
import 'package:fintuck/data/local/tables/user_table.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/user/domain/user_constants.dart';
import 'package:fintuck/features/workspaces/domain/workspace_constants.dart';
import 'package:flutter/material.dart' show ThemeMode;

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Users,
    Workspaces,
    Accounts,
    Funds,
    Categories,
    Transactions,
    TransactionFunds,
    AppState,
    PendingOperations,
  ],
  daos: [
    UserDao,
    WorkspaceDao,
    AccountDao,
    FundDao,
    CategoryDao,
    TransactionDao,
    TransactionFundDao,
    AppStateDao,
    PendingOperationDao,
    StatisticsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'fintuck_db'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(pendingOperations);
        await m.addColumn(transactions, transactions.deletedAt);
        await m.addColumn(transactionFunds, transactionFunds.deletedAt);
        await m.addColumn(appState, appState.activeUserUuid);
        await m.addColumn(appState, appState.currentSessionUuid);
        await m.addColumn(appState, appState.lastSyncAt);

        await m.alterTable(
          TableMigration(
            users,
            newColumns: [users.firebaseUid, users.deletedAt],
          ),
        );
        await m.alterTable(
          TableMigration(
            workspaces,
            newColumns: [workspaces.userUuid, workspaces.deletedAt],
            columnTransformer: {workspaces.userUuid: workspaces.ownerUuid},
          ),
        );

        await customStatement(
          "ALTER TABLE transaction_funds ADD COLUMN workspace_uuid TEXT NOT NULL DEFAULT ''",
        );
        await customStatement('''
          UPDATE transaction_funds
          SET workspace_uuid = (
            SELECT t.workspace_uuid FROM transactions t
            WHERE t.uuid = transaction_funds.transaction_uuid
          )
          WHERE workspace_uuid = ''
        ''');
      }
      if (from < 3) {
        await m.addColumn(users, users.completedOnboardings);
        await m.addColumn(appState, appState.askBeforeDeleteTransaction);
      }
      if (from < 4) {
        await m.dropColumn(accounts, 'initial_balance');
      }
      if (from < 5) {
        await m.addColumn(appState, appState.themeMode);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
