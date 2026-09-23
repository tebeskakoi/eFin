import 'package:isar/isar.dart';

part 'workspace.g.dart';

@collection
class Workspace {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: false)
  late String uuid;

  @Index()
  late String ownerId;

  late String name;
  
  String? iconCode;

  String currencyCode = "RUB";

  bool allowMembers = true;

  DateTime? archivedAt;

  late DateTime createdAt;

  late DateTime updatedAt;
}