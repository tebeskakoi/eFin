import 'package:fintuck/data/local/database.dart';

abstract interface class CloudDao {
  Future<void> writeBatch(List<PendingOperation> ops);

  Future<List<Map<String, dynamic>>> query({
    required String workspaceUuid,
    required String collection,
    DateTime? whereUpdatedAtAfter,
  });

  Future<Map<String, dynamic>?> getUser(String userFirebaseUid);

  Future<Map<String, dynamic>?> getWorkspace(String workspaceUuid);

  Future<List<Map<String, dynamic>>> getWorkspacesByOwnerUuid(String userUuid);

  Stream<List<Map<String, dynamic>>> watch({
    required String workspaceUuid,
    required String collection,
  });

  Stream<Map<String, dynamic>?> watchUser(String userFirebaseUid);

  Stream<Map<String, dynamic>?> watchWorkspace(String workspaceUuid);

  Future<void> setSession(
    String userFirebaseUid,
    String sessionUuid,
    Map<String, dynamic> data,
  );

  Stream<Map<String, dynamic>?> watchSession(
    String userFirebaseUid,
    String sessionUuid,
  );

  Future<void> revokeSession(String userFirebaseUid, String sessionUuid);

  Future<bool> hasCloudData(String userFirebaseUid);
}
