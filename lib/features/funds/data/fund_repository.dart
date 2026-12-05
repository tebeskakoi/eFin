import 'dart:async';

import 'package:drift/drift.dart';
import 'package:fintuck/core/analytics/analytics.dart';
import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/analytics/events/financial_events.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/fund_dao.dart';
import 'package:fintuck/data/local/daos/transaction_fund_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:uuid/uuid.dart';

enum FundField { balance }

class FundRepository extends BaseRepository {
  FundRepository(
    super._appStateDao,
    this._analytics,
    this._syncService,
    this._fundDao,
    this._transactionFundDao,
  );

  final Analytics _analytics;
  final SyncService _syncService;
  final FundDao _fundDao;
  final TransactionFundDao _transactionFundDao;

  Future<Result<Fund>> create({
    required String name,
    required int percent,
    Map<String, int>? allFundPercents,
    bool enqueue = true,
  }) async {
    logAction('Create fund');
    unawaited(_analytics.track(const FundCreated()));

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final now = DateTime.now();
    final trimmedName = name.trim();

    final validationError = _validateInput(
      name: trimmedName,
      percent: percent,
      allFundPercents: allFundPercents,
    );
    if (validationError.isFailure) return Failure(validationError.errorOrNull!);

    final percentUpdates = allFundPercents != null
        ? await _validateAndGetPercentUpdates(ws.uuid, allFundPercents)
        : null;
    if (percentUpdates != null && percentUpdates.isFailure) {
      return Failure(percentUpdates.errorOrNull!);
    }
    final fundUpdates = percentUpdates?.valueOrNull ?? [];

    final fund = Fund(
      uuid: const Uuid().v4(),
      workspaceUuid: ws.uuid,
      name: trimmedName,
      distributionPercent: percent,
      createdAt: now,
      updatedAt: now,
    );

    final result = await safeWrite(() async {
      await _fundDao.create(fund.toCompanion(true));
      await _fundDao.bulkUpdate(fundUpdates);
    });
    if (result.isFailure) return Failure(result.errorOrNull!);

    if (enqueue) {
      await _syncService.enqueue(entityType: 'funds', action: 'create');
    }

    return Success(fund);
  }

  Future<Result<AppError?>> edit(
    String uuid, {
    String? name,
    Map<String, int>? allFundPercents,
    bool enqueue = true,
  }) async {
    logAction('Edit fund');
    unawaited(_analytics.track(const FundEdited()));

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final trimmedName = name?.trim();

    final validationError = _validateInput(
      name: trimmedName,
      allFundPercents: allFundPercents,
    );
    if (validationError.isFailure) return validationError;

    final existFund = await safeRead(
      () => _fundDao.existInWorkspaceByUuid(ws.uuid, uuid),
    );
    if (existFund.isFailure) return Failure(existFund.errorOrNull!);
    if (existFund.valueOrNull! == false) return Failure(FundNotFound());

    FundsCompanion updatedFund = FundsCompanion(
      uuid: Value(uuid),
      updatedAt: Value(DateTime.now()),
    );

    if (trimmedName != null) {
      updatedFund = updatedFund.copyWith(name: Value(trimmedName));
    }

    final percentUpdates = allFundPercents != null
        ? await _validateAndGetPercentUpdates(ws.uuid, allFundPercents)
        : null;
    if (percentUpdates != null && percentUpdates.isFailure) {
      return Failure(percentUpdates.errorOrNull!);
    }
    final fundUpdates = percentUpdates?.valueOrNull ?? [];

    await safeWrite(() => _fundDao.bulkUpdate([updatedFund, ...fundUpdates]));

    return enqueue
        ? _syncService.enqueue(entityType: 'funds', action: 'edit')
        : const Success(null);
  }

  Future<Result<List<EnrichedFund>>> getAll({
    List<FundField> fields = const [],
  }) async {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final fundsResult = await safeRead(
      () => _fundDao.getByWorkspaceUuid(ws.uuid),
    );
    if (fundsResult.isFailure) return Failure(fundsResult.errorOrNull!);
    final funds = fundsResult.valueOrNull!;

    final enriched = funds.map(EnrichedFund.new).toList();

    if (!fields.any((f) => f == FundField.balance)) return Success(enriched);
    if (funds.isEmpty) return Success(enriched);

    final tfsResult = await safeRead(
      () =>
          _transactionFundDao.getByFundUuids(funds.map((f) => f.uuid).toList()),
    );
    if (tfsResult.isFailure) return Failure(tfsResult.errorOrNull!);

    final balanceByFund = <String, int>{};
    for (final tf in tfsResult.valueOrNull!) {
      balanceByFund[tf.fundUuid] =
          (balanceByFund[tf.fundUuid] ?? 0) + tf.amount;
    }
    for (final fund in enriched) {
      fund.balance = balanceByFund[fund.uuid] ?? 0;
    }

    return Success(enriched);
  }

  Stream<Result<List<EnrichedFund>>> watchAll({
    List<FundField> fields = const [],
  }) async* {
    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) {
      yield Failure(wsResult.errorOrNull!);
      return;
    }
    final ws = wsResult.valueOrNull!;

    final fundsStream = _fundDao.watchByWorkspaceUuid(ws.uuid);

    if (!fields.any((u) => u == FundField.balance)) {
      yield* fundsStream.map(
        (funds) => Success(funds.map(EnrichedFund.new).toList()),
      );
      return;
    }

    yield* fundsStream.switchMap((funds) {
      final fundUuids = funds.map((f) => f.uuid).toList();
      final enriched = funds.map(EnrichedFund.new).toList();

      return _transactionFundDao.watchByFundUuids(fundUuids).map((tfs) {
        final balanceByFund = <String, int>{};
        for (final tf in tfs) {
          balanceByFund[tf.fundUuid] =
              (balanceByFund[tf.fundUuid] ?? 0) + tf.amount;
        }
        for (final fund in enriched) {
          fund.balance = balanceByFund[fund.uuid] ?? 0;
        }
        return Success(enriched);
      });
    });
  }

  Future<Result<AppError?>> createSeed({
    required List<({String name, int percent})> initialFunds,
  }) async {
    logAction('Create funds seed');

    final wsResult = await requireWorkspace();
    if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
    final ws = wsResult.valueOrNull!;

    final fundsResult = await safeRead(
      () => _fundDao.getByWorkspaceUuid(ws.uuid),
    );
    if (fundsResult.isFailure) return Failure(fundsResult.errorOrNull!);
    if (fundsResult.valueOrNull!.isNotEmpty) {
      return Failure(FundsAlreadyExist());
    }

    final List<FundsCompanion> fundsCompanions = [
      for (final seed in initialFunds)
        FundsCompanion.insert(
          uuid: const Uuid().v4(),
          workspaceUuid: ws.uuid,
          name: seed.name,
          distributionPercent: Value(seed.percent),
        ),
    ];

    return await safeWrite(() => _fundDao.bulkCreate(fundsCompanions));
  }

  Result<AppError?> _validateInput({
    String? name,
    int? percent,
    Map<String, int>? allFundPercents,
  }) {
    if (name == null && percent == null && allFundPercents == null) {
      return Failure(NothingToUpdate());
    }

    if (name != null) {
      if (name.isEmpty) return Failure(EmptyFundName());
      if (name.length > FundConstants.maxNameLength) {
        return Failure(FundNameTooLong());
      }
    }
    if (percent != null && percent != 0 && allFundPercents == null) {
      return Failure(RebalanceRequired());
    }

    if (percent != null &&
        (percent < FundConstants.minPercent ||
            percent > FundConstants.maxPercent)) {
      return Failure(PercentageOutOfRange());
    }

    if (allFundPercents != null) {
      if (allFundPercents.values.any(
        (p) => p < FundConstants.minPercent || p > FundConstants.maxPercent,
      )) {
        return Failure(PercentageOutOfRange());
      }
      final sum =
          allFundPercents.values.fold(0, (a, b) => a + b) + (percent ?? 0);
      if (sum != FundConstants.totalPercent) {
        return Failure(InvalidTotalPercentage());
      }
    }

    return const Success(null);
  }

  Future<Result<List<FundsCompanion>>> _validateAndGetPercentUpdates(
    String wsUuid,
    Map<String, int> allFundPercents,
  ) async {
    final allFundUuidsResult = await safeRead(
      () => _fundDao.getUuidsByWorkspaceUuid(wsUuid),
    );
    if (allFundUuidsResult.isFailure) {
      return Failure(allFundUuidsResult.errorOrNull!);
    }
    final allFundUuids = allFundUuidsResult.valueOrNull!;
    if (allFundUuids.length != allFundPercents.length ||
        !allFundPercents.keys.toSet().containsAll(allFundUuids)) {
      return Failure(FundSetMismatch());
    }

    return Success(
      allFundPercents.entries
          .map(
            (fundPercent) => FundsCompanion(
              uuid: Value(fundPercent.key),
              distributionPercent: Value(fundPercent.value),
              updatedAt: Value(DateTime.now()),
            ),
          )
          .toList(),
    );
  }
}

final fundRepositoryProvider = Provider<FundRepository>((ref) {
  return FundRepository(
    ref.read(appStateDaoProvider),
    ref.read(analyticsProvider),
    ref.read(syncServiceProvider),
    ref.read(fundDaoProvider),
    ref.read(transactionFundDaoProvider),
  );
});
