import 'package:isar/isar.dart';

part 'user.g.dart';

@collection
class User {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: false)
  late String uuid;

  @Index(unique: true)
  late String tag;

  String name = "Пользователь";
  
  String? avatarId;

  String dateFormat = "D MMMM YYYY";

  int timeFormat = 24;

  int firstDayOfWeek = 1;

  late DateTime createdAt;

  late DateTime updatedAt;

  DateTime? deletedAt;
}