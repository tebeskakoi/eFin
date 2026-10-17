import 'package:drift/drift.dart';

class PendingOperations extends Table {
  TextColumn get uuid => text()();
  TextColumn get userFirebaseUid => text()();
  TextColumn get workspaceUuid => text()();
  TextColumn get entityType => text()();
  TextColumn get entityUuid => text().nullable()();
  TextColumn get action => text()();
  TextColumn get payload => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {uuid};
}
