import 'package:fintuck/core/enums/user_first_day_of_week.dart';
import 'package:fintuck/core/enums/user_time_format.dart';

class UserConstants {
  static const letters = 'abcdefghijklmnopqrstuvwxyz';
  static const lettersAndDigits = 'abcdefghijklmnopqrstuvwxyz0123456789';
  static const tagLength = 12;

  static const maxNameLength = 50;

  static const defaultDateFormat = 'D MMMM YYYY';
  static const defaultTimeFormat = UserTimeFormat.h24;
  static const defaultFirstDayOfWeek = UserFirstDayOfWeek.monday;
}
