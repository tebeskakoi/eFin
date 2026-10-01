import 'package:drift/drift.dart';
import 'package:efin/core/enums/user_first_day_of_week.dart';
import 'package:efin/core/enums/user_time_format.dart';

@TableIndex(name: 'idx_user_tag', columns: {#tag}, unique: true)
class Users extends Table {
  TextColumn     get uuid           => text()();
  TextColumn     get tag            => text()();
  TextColumn     get name           => text().withDefault(const Constant('Пользователь'))();
  TextColumn     get avatarUuid     => text().nullable()();
  TextColumn     get dateFormat     => text().withDefault(const Constant('D MMMM YYYY'))();
  TextColumn     get timeFormat     => textEnum<UserTimeFormat>()();
  TextColumn     get firstDayOfWeek => textEnum<UserFirstDayOfWeek>()();
  DateTimeColumn get createdAt      => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt      => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt      => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {uuid};
}
