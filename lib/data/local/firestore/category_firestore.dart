import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension CategoryFirestore on Category {
  static Category fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Category(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspaceUuid'] as String,
      name: data['name'] as String,
      iconCode: data['iconCode'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Category c) {
    return {
      'uuid': c.uuid,
      'workspaceUuid': c.workspaceUuid,
      'name': c.name,
      'iconCode': c.iconCode,
      'createdAt': c.createdAt.toIso8601String(),
      'updatedAt': c.updatedAt.toIso8601String(),
    };
  }
}
