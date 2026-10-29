import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension CategoryFirestore on Category {
  static Category fromFirestore(Map<String, dynamic> data) {
    return Category(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspace_uuid'] as String,
      name: data['name'] as String,
      iconCode: data['icon_code'] as String?,
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Category c) {
    return {
      'uuid': c.uuid,
      'workspace_uuid': c.workspaceUuid,
      'name': c.name,
      'icon_code': c.iconCode,
      'created_at': Timestamp.fromDate(c.createdAt),
      'updated_at': Timestamp.fromDate(c.updatedAt),
    };
  }
}
