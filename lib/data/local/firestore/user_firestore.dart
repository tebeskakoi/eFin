import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/core/enums/user_first_day_of_week.dart';
import 'package:fintuck/core/enums/user_time_format.dart';
import 'package:fintuck/data/local/database.dart';

extension UserFirestore on User {
  static User fromFirestore(Map<String, dynamic> data) {
    return User(
      uuid: data['uuid'] as String,
      firebaseUid: data['firebase_uid'] as String?,
      tag: data['tag'] as String,
      name: data['name'] as String?,
      avatarUuid: data['avatar_uuid'] as String?,
      dateFormat: data['date_format'] as String,
      timeFormat: UserTimeFormat.values.byName(data['time_format'] as String),
      firstDayOfWeek: UserFirstDayOfWeek.values.byName(
        data['first_day_of_week'] as String,
      ),
      completedOnboardings: data['completed_onboardings'] as String? ?? '',
      deletedAt: (data['deleted_at'] as Timestamp?)?.toDate(),
      createdAt: (data['created_at'] as Timestamp).toDate(),
      updatedAt: (data['updated_at'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(User u) {
    return {
      'uuid': u.uuid,
      'firebase_uid': u.firebaseUid,
      'tag': u.tag,
      'name': u.name,
      'avatar_uuid': u.avatarUuid,
      'date_format': u.dateFormat,
      'time_format': u.timeFormat.name,
      'first_day_of_week': u.firstDayOfWeek.name,
      'completed_onboardings': u.completedOnboardings,
      'deleted_at': u.deletedAt != null
          ? Timestamp.fromDate(u.deletedAt!)
          : null,
      'created_at': Timestamp.fromDate(u.createdAt),
      'updated_at': Timestamp.fromDate(u.updatedAt),
    };
  }
}
