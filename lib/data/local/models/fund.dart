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
}