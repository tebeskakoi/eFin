import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension WorkspaceFirestore on Workspace {
  static Workspace fromFirestore(
    Map<String, dynamic> data,
    String activeUserUuid,
  ) {
    return Workspace(
      uuid: data['uuid'] as String,
      ownerUuid: data['ownerUuid'] as String,
      userUuid: activeUserUuid,
      name: data['name'] as String?,
      iconCode: data['iconCode'] as String?,
      currencyCode: data['currencyCode'] as String,
      allowMembers: data['allowMembers'] as bool,
      deletedAt: (data['deletedAt'] as Timestamp?)?.toDate(),
      archivedAt: (data['archivedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Workspace w) {
    return {
      'uuid': w.uuid,
      'ownerUuid': w.ownerUuid,
      'members': {
        w.ownerUuid: 'owner',
      },
      'name': w.name,
      'iconCode': w.iconCode,
      'currencyCode': w.currencyCode,
      'allowMembers': w.allowMembers,
      'deletedAt': w.deletedAt?.toIso8601String(),
      'archivedAt': w.archivedAt?.toIso8601String(),
      'createdAt': w.createdAt.toIso8601String(),
      'updatedAt': w.updatedAt.toIso8601String(),
    };
  }
}
