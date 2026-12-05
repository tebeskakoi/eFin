import 'package:drift/drift.dart';
import 'package:fintuck/data/local/tables/user_table.dart';
import 'package:fintuck/data/local/tables/workspace_table.dart';
import 'package:flutter/material.dart' show ThemeMode;

class AppState extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get activeWorkspaceUuid => text().nullable().references(
    Workspaces,
    #uuid,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get activeUserUuid =>
      text().nullable().references(Users, #uuid, onDelete: KeyAction.setNull)();
  TextColumn get currentSessionUuid => text().nullable()();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();
  BoolColumn get askBeforeDeleteTransaction =>
      boolean().withDefault(const Constant(true))();
  TextColumn get themeMode =>
      textEnum<ThemeMode>().withDefault(const Constant('system'))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (id = 1)'];
}
