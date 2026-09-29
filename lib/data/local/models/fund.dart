import 'package:isar/isar.dart';

part 'fund.g.dart';

@collection
class Fund {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index()
  late String workspaceId;

  late String name;

  String? description;

  String? iconCode;

  int distributionPercent = 0;

  @ignore
  int? balance;

  DateTime? archivedAt;

  late DateTime createdAt;

  late DateTime updatedAt;

  Fund copyWith({
    String? workspaceId,
    String? name,
    String? description,
    bool resetDescription = false,
    String? iconCode,
    bool resetIconCode = false,
    int? distributionPercent,
    int? balance,
    bool resetBalance = false,
    DateTime? archivedAt,
    bool resetArchivedAt = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Fund()
      ..id = id
      ..uuid = uuid
      ..workspaceId = workspaceId ?? this.workspaceId
      ..name = name ?? this.name
      ..description = resetDescription ? null : (description ?? this.description)
      ..iconCode = resetIconCode ? null : (iconCode ?? this.iconCode)
      ..distributionPercent = distributionPercent ?? this.distributionPercent
      ..balance = resetBalance ? null : (balance ?? this.balance)
      ..archivedAt = resetArchivedAt ? null : (archivedAt ?? this.archivedAt)
      ..createdAt = createdAt ?? this.createdAt
      ..updatedAt = updatedAt ?? this.updatedAt;
  }
}
