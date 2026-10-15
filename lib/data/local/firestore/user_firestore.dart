import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fintuck/core/enums/user_first_day_of_week.dart';
import 'package:fintuck/core/enums/user_time_format.dart';
import 'package:fintuck/data/local/database.dart';

extension UserFirestore on User {
  static User fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return User(
      uuid: data['uuid'] as String,
      firebaseUid: data['firebaseUid'] as String?,
      tag: data['tag'] as String,
      name: data['name'] as String?,
      avatarUuid: data['avatarUuid'] as String?,
      dateFormat: data['dateFormat'] as String,
      timeFormat: UserTimeFormat.values.byName(data['timeFormat'] as String),
      firstDayOfWeek: UserFirstDayOfWeek.values.byName(
        data['firstDayOfWeek'] as String,
      ),
      deletedAt: (data['deletedAt'] as Timestamp?)?.toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  static Map<String, dynamic> toFirestore(User u) {
    return {
      'uuid': u.uuid,
      'firebaseUid': u.firebaseUid,
      'tag': u.tag,
      'name': u.name,
      'avatarUuid': u.avatarUuid,
      'dateFormat': u.dateFormat,
      'timeFormat': u.timeFormat.name,
      'firstDayOfWeek': u.firstDayOfWeek.name,
      'deletedAt': u.deletedAt == null
          ? null
          : Timestamp.fromDate(u.deletedAt!),
      'createdAt': Timestamp.fromDate(u.createdAt),
      'updatedAt': Timestamp.fromDate(u.updatedAt),
    };
  }
}
