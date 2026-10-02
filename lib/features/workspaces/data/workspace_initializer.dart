import 'dart:math';

import 'package:drift/drift.dart';
import 'package:efin/core/enums/user_first_day_of_week.dart';
import 'package:efin/core/enums/user_time_format.dart';
import 'package:efin/data/local/dao/app_state_dao.dart';
import 'package:efin/data/local/dao/user_dao.dart';
import 'package:efin/data/local/dao/workspace_dao.dart';
import 'package:efin/data/local/database.dart';
import 'package:uuid/uuid.dart';

class WorkspaceInitializer {
  WorkspaceInitializer._(this._appStateDao, this._userDao, this._workspaceDao);

  static WorkspaceInitializer? _instance;

  /// Вызываем один раз при старте приложения
  static void init(AppStateDao appStateDao, UserDao userDao, WorkspaceDao workspaceDao) {
    _instance ??= WorkspaceInitializer._(appStateDao, userDao, workspaceDao);
  }

  /// Получить готовый экземпляр
  static WorkspaceInitializer get I {
    if (_instance == null) {
      throw StateError('WorkspaceInitializer не инициализирован. '
          'Вызовите WorkspaceInitializer.init() при старте приложения.');
    }
    return _instance!;
  }

  final AppStateDao _appStateDao;
  final UserDao _userDao;
  final WorkspaceDao _workspaceDao;

  WorkspacesCompanion? _cachedWorkspace;
  bool _initialized = false;

  /// Главный метод — вызывается в начале каждого метода репозитория.
  /// При первом вызове делает всю работу, при последующих — отдаёт кэш.
  Future<WorkspacesCompanion> ensureWorkspace() async {
    if (_initialized) {
      return _cachedWorkspace!;
    }

    _cachedWorkspace = (await _appStateDao.getActiveWorkspace())?.toCompanion(true);

    if (_cachedWorkspace != null) {
      _initialized = true;
      return _cachedWorkspace!;
    }

    final workspaces = await _workspaceDao.getAll();

    if (workspaces.isEmpty) {
      final user = await _userDao.getCurrent();
      String ownerUuid;

      if (user == null) {
        ownerUuid = const Uuid().v4();
        await _userDao.create(UsersCompanion.insert(
          uuid: ownerUuid,
          tag: _randomTag(),
          timeFormat: UserTimeFormat.h24,
          firstDayOfWeek: UserFirstDayOfWeek.monday,
        ));
      } else {
        ownerUuid = user.uuid;
      }

      final workspaceUuid = const Uuid().v4();
      _cachedWorkspace = WorkspacesCompanion.insert(
        uuid: workspaceUuid,
        ownerUuid: ownerUuid,
        allowMembers: Value(false),
      );
      await _workspaceDao.create(_cachedWorkspace!);
    } else {
      _cachedWorkspace = workspaces.first.toCompanion(true);
    }

    await _appStateDao.setActiveWorkspaceUuid(_cachedWorkspace!.uuid.value);
    _initialized = true;
    return _cachedWorkspace!;
  }

  /// Если пользователь сменил воркспейс — сбрасываем кэш
  void invalidate() {
    _initialized = false;
    _cachedWorkspace = null;
  }

  String _randomTag() {
    const letters = 'abcdefghijklmnopqrstuvwxyz';
    const lettersAndDigits = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();

    final first = letters[random.nextInt(letters.length)];
    final rest = List.generate(
      11,
      (_) => lettersAndDigits[random.nextInt(lettersAndDigits.length)],
    ).join();

    return '$first$rest';
  }
}
