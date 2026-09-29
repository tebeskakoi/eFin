import 'package:isar/isar.dart';

part 'category.g.dart';

@collection
class Category {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index(composite: [CompositeIndex('name')], unique: true)
  late String workspaceId;

  late String name;

  String? iconCode;

  late DateTime createdAt;

  late DateTime updatedAt;
}
