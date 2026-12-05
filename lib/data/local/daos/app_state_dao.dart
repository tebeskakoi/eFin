import 'package:drift/drift.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/tables/app_state_table.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

part 'app_state_dao.g.dart';

@DriftAccessor(tables: [AppState])
class AppStateDao extends DatabaseAccessor<AppDatabase>
    with _$AppStateDaoMixin {
  AppStateDao(super.db);

  Stream<AppStateData?> watchAppState() => select(appState).watchSingleOrNull();

  Future<Workspace?> getActiveWorkspace() async {
    final result = await managers.appState
        .withReferences((p) => p(activeWorkspaceUuid: true))
        .getSingleOrNull();
    return result?.$2.activeWorkspaceUuid?.prefetchedData?.firstOrNull;
  }

  Stream<String?> watchActiveWorkspaceUuid() =>
      select(appState).watchSingleOrNull().map((a) => a?.activeWorkspaceUuid);

  Future<void> setActiveWorkspaceUuid(String workspaceUuid) {
    FirebaseCrashlytics.instance.setCustomKey(
      'active_workspace_uuid',
      workspaceUuid,
    );

    return into(appState).insertOnConflictUpdate(
      AppStateCompanion.insert(
        id: const Value(1),
        activeWorkspaceUuid: Value(workspaceUuid),
      ),
    );
  }

  Future<User?> getActiveUser() async {
    final result = await managers.appState
        .withReferences((p) => p(activeUserUuid: true))
        .getSingleOrNull();
    return result?.$2.activeUserUuid?.prefetchedData?.firstOrNull;
  }

  Stream<User?> watchActiveUser() async* {
    final result = managers.appState
        .withReferences((p) => p(activeUserUuid: true))
        .watchSingleOrNull();
    yield* result.asyncMap(
      (u) => u?.$2.activeUserUuid?.prefetchedData?.firstOrNull,
    );
  }

  Future<void> setActiveUserUuid(String userUuid) => into(appState)
      .insertOnConflictUpdate(
        AppStateCompanion.insert(
          id: const Value(1),
          activeUserUuid: Value(userUuid),
        ),
      );

  Future<String?> getCurrentSessionUuid() async =>
      (await select(appState).getSingleOrNull())?.currentSessionUuid;

  Future<void> setCurrentSessionUuid(String? sessionUuid) =>
      into(appState).insertOnConflictUpdate(
        AppStateCompanion.insert(
          id: const Value(1),
          currentSessionUuid: Value(sessionUuid),
        ),
      );

  Future<DateTime?> getLastSyncAt() async =>
      (await select(appState).getSingleOrNull())?.lastSyncAt;

  Future<void> setLastSyncAt(DateTime? lastSyncAt) => into(appState)
      .insertOnConflictUpdate(
        AppStateCompanion.insert(
          id: const Value(1),
          lastSyncAt: Value(lastSyncAt),
        ),
      );

  Future<bool> getAskBeforeDeleteTransaction() async =>
      (await select(appState).getSingleOrNull())?.askBeforeDeleteTransaction ??
      true;

  Future<void> setAskBeforeDeleteTransaction(bool value) =>
      into(appState).insertOnConflictUpdate(
        AppStateCompanion.insert(
          id: const Value(1),
          askBeforeDeleteTransaction: Value(value),
        ),
      );

  Future<ThemeMode> getThemeMode() async =>
      (await select(appState).getSingleOrNull())?.themeMode ?? ThemeMode.system;

  Future<void> setThemeMode(ThemeMode value) => into(appState)
      .insertOnConflictUpdate(
        AppStateCompanion.insert(id: const Value(1), themeMode: Value(value)),
      );
}
