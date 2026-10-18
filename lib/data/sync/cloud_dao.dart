import 'package:fintuck/data/local/database.dart';

abstract interface class CloudDao {
  Future<void> writeBatch(List<PendingOperation> ops);

  Future<List<Map<String, dynamic>>> query({
    required String userFirebaseUid,
    required String workspaceUuid,
    required String collection,
    DateTime? whereUpdatedAtAfter,
  });
}
