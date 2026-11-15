import 'package:fintuck/data/local/database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final userDaoProvider = Provider((ref) => ref.read(databaseProvider).userDao);
final workspaceDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).workspaceDao,
);
final accountDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).accountDao,
);
final fundDaoProvider = Provider((ref) => ref.read(databaseProvider).fundDao);

final transactionDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).transactionDao,
);
final categoryDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).categoryDao,
);
final transactionFundDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).transactionFundDao,
);

final appStateDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).appStateDao,
);

final appStateProvider = StreamProvider<AppStateData?>(
  (ref) => ref.watch(appStateDaoProvider).watchAppState(),
);

final pendingOperationDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).pendingOperationDao,
);

final statisticsDaoProvider = Provider(
  (ref) => ref.read(databaseProvider).statisticsDao,
);
