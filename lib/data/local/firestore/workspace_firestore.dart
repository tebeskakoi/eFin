import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension WorkspaceFirestore on Workspace {
  static Workspace fromFirestore(
    Map<String, dynamic> data,
    String activeUserUuid,
  ) {
    return Workspace(
      uuid: data['uuid'] as String,
      ownerUuid: data['owner_uuid'] as String,
      userUuid: activeUserUuid,
      name: data['name'] as String?,
      iconCode: data['icon_code'] as String?,
      currencyCode: data['currency_code'] as String,
      allowMembers: data['allow_members'] as bool,
      deletedAt: (data['deleted_at'] as Timestamp?)?.toDate(),
      archivedAt: (data['archived_at'] as Timestamp?)?.toDate(),
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Workspace w) {
    return {
      'uuid': w.uuid,
      'owner_uuid': w.ownerUuid,
      'members': {w.ownerUuid: 'owner'},
      'name': w.name,
      'icon_code': w.iconCode,
      'currency_code': w.currencyCode,
      'allow_members': w.allowMembers,
      'deleted_at': w.deletedAt != null
          ? Timestamp.fromDate(w.deletedAt!)
          : null,
      'archived_at': w.archivedAt != null
          ? Timestamp.fromDate(w.archivedAt!)
          : null,
      'created_at': Timestamp.fromDate(w.createdAt),
      'updated_at': Timestamp.fromDate(w.updatedAt),
    };
  }
}
