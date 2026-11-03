import 'package:drift/drift.dart';
import 'package:fintuck/core/enums/user_first_day_of_week.dart';
import 'package:fintuck/core/enums/user_time_format.dart';
import 'package:fintuck/features/user/domain/user_constants.dart';

@TableIndex(name: 'idx_user_tag', columns: {#tag}, unique: true)
class Users extends Table {
  TextColumn get uuid => text()();
  TextColumn get firebaseUid => text().nullable().unique()();
  TextColumn get tag => text()();
  TextColumn get name => text().nullable()();
  TextColumn get avatarUuid => text().nullable()();
  TextColumn get dateFormat =>
      text().withDefault(const Constant(UserConstants.defaultDateFormat))();
  TextColumn get timeFormat => textEnum<UserTimeFormat>()();
  TextColumn get firstDayOfWeek => textEnum<UserFirstDayOfWeek>()();
  TextColumn get completedOnboardings =>
      text().withDefault(const Constant(''))();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
