import 'package:drift/drift.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/app_state_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:flutter/material.dart';

abstract class BaseRepository {
  const BaseRepository(this._appStateDao);

  final AppStateDao _appStateDao;
  AppStateDao get appStateDao => _appStateDao;

  Future<User?> getActiveUser() => _appStateDao.getActiveUser();

  Future<Result<Workspace>> requireWorkspace() async {
    final ws = await _appStateDao.getActiveWorkspace();
    if (ws == null) return Failure(NoActiveWorkspace());
    return Success(ws);
  }

  Future<Result<User>> requireUser() async {
    final user = await _appStateDao.getActiveUser();
    if (user == null) return Failure(ActiveUserNotFound());
    return Success(user);
  }

  Future<Result<AppError?>> safeWrite(Future<void> Function() action) async {
    try {
      await _appStateDao.db.transaction(action);
      return const Success(null);
    } catch (e, st) {
      debugPrint('safeWrite failed: $e\n$st');
      return Failure(DatabaseError());
    }
  }

  Future<Result<T>> safeRead<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } catch (e, st) {
      debugPrint('safeRead failed: $e\n$st');
      return Failure<T>(DatabaseError());
    }
  }
}
