import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/app_state_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:fintuck/features/workspaces/data/workspace_repository.dart';

class WorkspaceInitializer {
  WorkspaceInitializer._(
    this._appStateDao,
    this._userRepository,
    this._workspaceRepository,
  );

  static WorkspaceInitializer? _instance;

  static void init(
    AppStateDao appStateDao,
    UserRepository userRepository,
    WorkspaceRepository workspaceRepository,
  ) {
    _instance ??= WorkspaceInitializer._(
      appStateDao,
      userRepository,
      workspaceRepository,
    );
  }

  static WorkspaceInitializer get I {
    final instance = _instance;
    if (instance == null) {
      throw StateError(
        'WorkspaceInitializer не инициализирован. '
        'Вызовите WorkspaceInitializer.init() при старте приложения.',
      );
    }
    return instance;
  }

  final AppStateDao _appStateDao;
  final UserRepository _userRepository;
  final WorkspaceRepository _workspaceRepository;

  Workspace? _cachedWorkspace;
  bool _initialized = false;

  Future<Workspace> ensureWorkspace() async {
    if (_initialized) return _cachedWorkspace!;

    final active = await _appStateDao.getActiveWorkspace();
    if (active != null) {
      _cache(active);
      return active;
    }

    final workspacesResult = await _workspaceRepository.getAll();
    _throwIfFailure(workspacesResult);
    final workspaces = workspacesResult.valueOrNull!;

    if (workspaces.isNotEmpty) {
      final workspace = workspaces.first;
      await _appStateDao.setActiveWorkspaceUuid(workspace.uuid);
      _cache(workspace);
      return workspace;
    }

    final hasUser = await _userRepository.hasCurrentUser();
    _throwIfFailure(hasUser);
    if (!hasUser.valueOrNull!) {
      final create = await _userRepository.create();
      _throwIfFailure(create);
    }

    final wsResult = await _workspaceRepository.create();
    _throwIfFailure(wsResult);

    final created = await _appStateDao.getActiveWorkspace();
    if (created == null) throw StateError('Не удалось создать workspace');

    _cache(created);
    return created;
  }

  void _cache(Workspace workspace) {
    _cachedWorkspace = workspace;
    _initialized = true;
  }

  void _throwIfFailure(Result<dynamic> result) {
    if (result.isFailure) throw result.errorOrNull!;
  }

  void invalidate() {
    _initialized = false;
    _cachedWorkspace = null;
  }
}
