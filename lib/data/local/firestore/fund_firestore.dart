import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/data/local/database.dart';

extension FundFirestore on Fund {
  static Fund fromFirestore(Map<String, dynamic> data) {
    return Fund(
      uuid: data['uuid'] as String,
      workspaceUuid: data['workspace_uuid'] as String,
      name: data['name'] as String,
      description: data['description'] as String?,
      iconCode: data['icon_code'] as String?,
      distributionPercent: (data['distribution_percent'] as num).toInt(),
      archivedAt: (data['archived_at'] as Timestamp?)?.toDate(),
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(Fund f) {
    return {
      'uuid': f.uuid,
      'workspace_uuid': f.workspaceUuid,
      'name': f.name,
      'description': f.description,
      'icon_code': f.iconCode,
      'distribution_percent': f.distributionPercent,
      'archived_at': f.archivedAt != null
          ? Timestamp.fromDate(f.archivedAt!)
          : null,
      'created_at': Timestamp.fromDate(f.createdAt),
      'updated_at': Timestamp.fromDate(f.updatedAt),
    };
  }
}
