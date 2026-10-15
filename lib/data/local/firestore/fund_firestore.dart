import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension FundFirestore on Fund {
  static Fund fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return Fund(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspaceUuid'] as String,
      name: data['name'] as String,
      description: data['description'] as String?,
      iconCode: data['iconCode'] as String?,
      distributionPercent: data['distributionPercent'] as int,
      archivedAt: (data['archivedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Fund f) {
    return {
      'uuid': f.uuid,
      'workspaceUuid': f.workspaceUuid,
      'name': f.name,
      'description': f.description,
      'iconCode': f.iconCode,
      'distributionPercent': f.distributionPercent,
      'archivedAt': f.archivedAt == null
          ? null
          : Timestamp.fromDate(f.archivedAt!),
      'createdAt': Timestamp.fromDate(f.createdAt),
      'updatedAt': Timestamp.fromDate(f.updatedAt),
    };
  }
}
