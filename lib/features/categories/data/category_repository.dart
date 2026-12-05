import 'dart:async';

import 'package:fintuck/core/analytics/analytics.dart';
import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/analytics/events/financial_events.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/category_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/categories/domain/category_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class CategoryRepository extends BaseRepository {
  CategoryRepository(
    super._appStateDao,
    this._syncService,
    this._categoryDao,
    this._analytics,
  );

  final SyncService _syncService;
  final CategoryDao _categoryDao;
  final Analytics _analytics;

  Future<Result<Category>> create(String name, {bool enqueue = true}) async {
    logAction('Create category');
    unawaited(_analytics.track(const CategoryCreated()));

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final now = DateTime.now();
    final trimmedName = name.trim();

    if (trimmedName.isEmpty) return Failure(EmptyTransactionCategory());
    if (trimmedName.length > CategoryConstants.maxNameLength) {
      return Failure(CategoryNameTooLong());
    }

    final existingResult = await safeRead(
      () => _categoryDao.getByWorkspaceUuidAndName(ws.uuid, trimmedName),
    );
    if (existingResult.isFailure) return Failure(existingResult.errorOrNull!);
    final existing = existingResult.valueOrNull;
    if (existing != null) return Success(existing);

    final cat = Category(
      uuid: const Uuid().v4(),
      workspaceUuid: ws.uuid,
      name: trimmedName,
      createdAt: now,
      updatedAt: now,
    );

    final result = await safeWrite(
      () => _categoryDao.create(cat.toCompanion(true)),
    );
    if (result.isFailure) return Failure(result.errorOrNull!);

    if (enqueue) await _enqueue('create', cat);

    return Success(cat);
  }

  Future<Result<List<Category>>> getAll({int limit = 100, int? offset}) async {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    if (limit < 1) return Failure(InvalidLimit());
    if (offset != null && offset < 0) return Failure(InvalidOffset());

    return safeRead(
      () => _categoryDao.getByWorkspaceUuid(
        ws.uuid,
        limit: limit,
        offset: offset,
      ),
    );
  }

  Future<void> _enqueue(String action, Category cat) async {
    final result = await _syncService.enqueue(
      entityType: 'categories',
      entityUuid: cat.uuid,
      action: action,
    );
    if (result.isFailure) {
      debugPrint(
        'enqueue failed for categories/$action: ${result.errorOrNull}',
      );
    }
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(
    ref.read(appStateDaoProvider),
    ref.read(syncServiceProvider),
    ref.read(categoryDaoProvider),
    ref.read(analyticsProvider),
  );
});
