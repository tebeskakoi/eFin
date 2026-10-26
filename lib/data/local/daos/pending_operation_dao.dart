import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/pending_operation_table.dart';

part 'pending_operation_dao.g.dart';

@DriftAccessor(tables: [PendingOperations])
class PendingOperationDao extends DatabaseAccessor<AppDatabase>
    with _$PendingOperationDaoMixin {
  PendingOperationDao(super.db);

  Future<void> enqueue(PendingOperationsCompanion operation) =>
      into(pendingOperations).insert(operation);

  Future<List<PendingOperation>> getPending({int limit = 100}) =>
      (select(pendingOperations)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
            ..limit(limit))
          .get();

  Future<void> deleteByUuids(List<String> uuids) =>
      (delete(pendingOperations)..where((f) => f.uuid.isIn(uuids))).go();

  Future<void> deleteAll() => delete(pendingOperations).go();

  Stream<int> watchCount() =>
      (selectOnly(pendingOperations)
            ..addColumns([pendingOperations.uuid.count()]))
          .map((row) => row.read(pendingOperations.uuid.count())!)
          .watchSingle();
}
