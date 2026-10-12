import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result/result.dart';
import 'package:efin/data/local/daos/category_dao.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/database_providers.dart';
import 'package:efin/core/repositories/base_repository.dart';
import 'package:efin/features/onboarding/data/workspace_initializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CategoryRepository extends BaseRepository {
  static const _defaultLimit = 100;

  CategoryRepository(this._categoryDao,);

  final CategoryDao _categoryDao;

  Future<String> _getWorkspaceUuid() async =>
      (await WorkspaceInitializer.I.ensureWorkspace()).uuid;

  Future<Result<List<Category>>> getAll({
    int limit = _defaultLimit,
    int? offset,
  }) async {
    final workspaceUuid = await _getWorkspaceUuid();

    if (limit < 1) return Failure(InvalidLimit());
    if (offset != null && offset < 0) return Failure(InvalidOffset());

    return safeRead(() async =>
        Success(await _categoryDao.getByWorkspaceUuid(workspaceUuid, limit: limit, offset: offset)));
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(
    ref.read(categoryDaoProvider),
  );
});
