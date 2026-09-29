import 'package:efin/core/enums/user_first_day_of_week.dart';
import 'package:efin/core/enums/user_time_format.dart';
import 'package:isar/isar.dart';

part 'user.g.dart';

@collection
class User {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String uuid;

  @Index(unique: true, replace: true)
  late String tag;

  String name = "Пользователь";

  String? avatarId;

  String dateFormat = "D MMMM YYYY";

  @Enumerated(EnumType.name)
  UserTimeFormat timeFormat = UserTimeFormat.h24;

  @Enumerated(EnumType.name)
  UserFirstDayOfWeek firstDayOfWeek = UserFirstDayOfWeek.monday;

  late DateTime createdAt;

  late DateTime updatedAt;

  DateTime? deletedAt;
}
