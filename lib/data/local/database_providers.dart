import 'package:efin/data/local/database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final fundDaoProvider = Provider((ref) => ref.read(databaseProvider).fundDao);
final transactionDaoProvider = Provider((ref) => ref.read(databaseProvider).transactionDao);
final accountDaoProvider = Provider((ref) => ref.read(databaseProvider).accountDao);
final categoryDaoProvider = Provider((ref) => ref.read(databaseProvider).categoryDao);
final userDaoProvider = Provider((ref) => ref.read(databaseProvider).userDao);
final workspaceDaoProvider = Provider((ref) => ref.read(databaseProvider).workspaceDao);