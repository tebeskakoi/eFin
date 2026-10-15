import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension WorkspaceFirestore on Workspace {
  static Workspace fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Workspace(
      uuid: data['uuid'] as String,
      ownerUuid: data['ownerUuid'] as String,
      userUuid: data['userUuid'] as String,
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
      'userUuid': w.userUuid,
      'name': w.name,
      'iconCode': w.iconCode,
      'currencyCode': w.currencyCode,
      'allowMembers': w.allowMembers,
      'deletedAt': w.deletedAt == null
          ? null
          : Timestamp.fromDate(w.deletedAt!),
      'archivedAt': w.archivedAt == null
          ? null
          : Timestamp.fromDate(w.archivedAt!),
      'createdAt': Timestamp.fromDate(w.createdAt),
      'updatedAt': Timestamp.fromDate(w.updatedAt),
    };
  }
}
