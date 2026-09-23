// lib/data/local/models/fund.dart
import 'package:isar/isar.dart';

part 'fund.g.dart';

@collection
class Fund {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: false)
  late String uuid;

  @Index()
  late String workspaceId;

  late String name;
  
  String? description;
  
  String? iconCode;

  int distributionPercent = 0;

  DateTime? archivedAt;

  late DateTime createdAt;
  
  late DateTime updatedAt;

  Fund copyWith({
    Id? id,
    String? uuid,
    String? workspaceId,
    String? name,
    String? description,
    String? iconCode,
    int? distributionPercent,
    DateTime? archivedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Fund()
      ..id = id ?? this.id
      ..uuid = uuid ?? this.uuid
      ..workspaceId = workspaceId ?? this.workspaceId
      ..name = name ?? this.name
      ..description = description ?? this.description
      ..iconCode = iconCode ?? this.iconCode
      ..distributionPercent = distributionPercent ?? this.distributionPercent
      ..archivedAt = archivedAt ?? this.archivedAt
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}