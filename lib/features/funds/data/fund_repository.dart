import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/fund_dao.dart';
import 'package:fintuck/data/local/daos/transaction_fund_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/local/firestore/fund_firestore.dart';
import 'package:fintuck/data/local/models/enriched_fund.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/funds/domain/fund_constants.dart';
import 'package:fintuck/features/onboarding/data/workspace_initializer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:uuid/uuid.dart';

class FundRepository extends BaseRepository {
  FundRepository(this._fundDao, this._transactionFundDao, this._syncService);

  final FundDao _fundDao;
  final TransactionFundDao _transactionFundDao;
  final SyncService _syncService;

  Future<String> _getWorkspaceUuid() async =>
      (await WorkspaceInitializer.I.ensureWorkspace()).uuid;

  Future<Result<AppError?>> create({
    required String name,
    required int percent,
    Map<String, int>? allFundPercents,
  }) async {
    final workspaceUuid = await _getWorkspaceUuid();
    final trimmedName = name.trim();

    final validationError = _validateInput(
      name: trimmedName,
      percent: percent,
      allFundPercents: allFundPercents,
    );
    if (validationError != null) return Failure(validationError);

    final percentUpdates = allFundPercents != null
        ? await _validateAndGetPercentUpdates(workspaceUuid, allFundPercents)
        : null;
    if (percentUpdates != null && percentUpdates.isFailure) {
      return Failure(percentUpdates.errorOrNull!);
    }
    final fundUpdates = percentUpdates?.valueOrNull ?? [];

    final newFund = FundsCompanion.insert(
      uuid: const Uuid().v4(),
      workspaceUuid: workspaceUuid,
      name: trimmedName,
      distributionPercent: Value(percent),
    );

    final result = await safeWrite(() async {
      await _fundDao.create(newFund);
      await _fundDao.bulkUpdate(fundUpdates);
    });
    return _enqueueAllFunds(result, workspaceUuid, 'create');
  }

  Future<Result<AppError?>> edit(
    String uuid, {
    String? name,
    Map<String, int>? allFundPercents,
  }) async {
    final workspaceUuid = await _getWorkspaceUuid();
    final trimmedName = name?.trim();

    final validationError = _validateInput(
      name: trimmedName,
      allFundPercents: allFundPercents,
    );
    if (validationError != null) return Failure(validationError);

    final existFund = await safeRead(
      () async =>
          Success(await _fundDao.existInWorkspaceByUuid(workspaceUuid, uuid)),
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
        ? await _validateAndGetPercentUpdates(workspaceUuid, allFundPercents)
        : null;
    if (percentUpdates != null && percentUpdates.isFailure) {
      return Failure(percentUpdates.errorOrNull!);
    }
    final fundUpdates = percentUpdates?.valueOrNull ?? [];

    final result = await safeWrite(
      () => _fundDao.bulkUpdate([...fundUpdates, updatedFund]),
    );
    return _enqueueAllFunds(result, workspaceUuid, 'edit');
  }

  Future<Result<List<EnrichedFund>>> getAll({
    bool includeBalance = false,
  }) async {
    final workspaceUuid = await _getWorkspaceUuid();

    final fundsResult = await safeRead(
      () async => Success(await _fundDao.getByWorkspaceUuid(workspaceUuid)),
    );
    if (fundsResult.isFailure) return Failure(fundsResult.errorOrNull!);
    final fundsData = fundsResult.valueOrNull!;
    final List<String> fundUuids = fundsData.map((f) => f.uuid).toList();
    final List<EnrichedFund> funds = fundsData.map(EnrichedFund.new).toList();

    if (!includeBalance) return Success(funds);

    final transactionFundsResult = await safeRead(
      () async => Success(await _transactionFundDao.getByFundUuids(fundUuids)),
    );
    if (transactionFundsResult.isFailure) {
      return Failure(transactionFundsResult.errorOrNull!);
    }

    final balanceByFund = <String, int>{};
    for (final tf in transactionFundsResult.valueOrNull!) {
      balanceByFund[tf.fundUuid] =
          (balanceByFund[tf.fundUuid] ?? 0) + tf.amount;
    }

    for (final fund in funds) {
      fund.balance = balanceByFund[fund.uuid] ?? 0;
    }

    return Success(funds);
  }

  Stream<Result<List<EnrichedFund>>> watchAll({
    bool includeBalance = false,
  }) async* {
    final workspaceUuid = await _getWorkspaceUuid();

    final fundsStream = _fundDao.watchByWorkspaceUuid(workspaceUuid);

    if (!includeBalance) {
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
    final workspaceUuid = await _getWorkspaceUuid();

    final fundsResult = await safeRead(
      () async => Success(await _fundDao.getByWorkspaceUuid(workspaceUuid)),
    );
    if (fundsResult.isFailure) return Failure(fundsResult.errorOrNull!);
    if (fundsResult.valueOrNull!.isNotEmpty) {
      return Failure(FundsAlreadyExist());
    }

    final List<FundsCompanion> fundsCompanions = [
      for (final seed in initialFunds)
        FundsCompanion.insert(
          uuid: const Uuid().v4(),
          workspaceUuid: workspaceUuid,
          name: seed.name,
          distributionPercent: Value(seed.percent),
        ),
    ];

    final result = await safeWrite(() => _fundDao.bulkCreate(fundsCompanions));
    return _enqueueAllFunds(result, workspaceUuid, 'create');
  }

  AppError? _validateInput({
    String? name,
    int? percent,
    Map<String, int>? allFundPercents,
  }) {
    if (name == null && percent == null && allFundPercents == null) {
      return NothingToUpdate();
    }

    if (name != null) {
      if (name.isEmpty) return EmptyFundName();
      if (name.length > FundConstants.maxNameLength) return FundNameTooLong();
    }
    if (percent != null && percent != 0 && allFundPercents == null) {
      return RebalanceRequired();
    }

    if (percent != null &&
        (percent < FundConstants.minPercent ||
            percent > FundConstants.maxPercent)) {
      return PercentageOutOfRange();
    }

    if (allFundPercents != null) {
      if (allFundPercents.values.any(
        (p) => p < FundConstants.minPercent || p > FundConstants.maxPercent,
      )) {
        return PercentageOutOfRange();
      }
      final sum =
          allFundPercents.values.fold(0, (a, b) => a + b) + (percent ?? 0);
      if (sum != FundConstants.totalPercent) return InvalidTotalPercentage();
    }

    return null;
  }

  Future<Result<List<FundsCompanion>>> _validateAndGetPercentUpdates(
    String workspaceUuid,
    Map<String, int> allFundPercents,
  ) async {
    final allFundUuids = await safeRead(
      () async =>
          Success(await _fundDao.getUuidsByWorkspaceUuid(workspaceUuid)),
    );
    if (allFundUuids.isFailure) return Failure(allFundUuids.errorOrNull!);
    if (allFundUuids.valueOrNull!.length != allFundPercents.length ||
        !allFundUuids.valueOrNull!.toSet().containsAll(allFundPercents.keys)) {
      return Failure(FundSetMismatch());
    }

    return Success([
      for (final fundPercent in allFundPercents.entries)
        FundsCompanion(
          uuid: Value(fundPercent.key),
          distributionPercent: Value(fundPercent.value),
          updatedAt: Value(DateTime.now()),
        ),
    ]);
  }

  Future<Result<AppError?>> _enqueueAllFunds(
    Result<AppError?> result,
    String workspaceUuid,
    String action,
  ) async {
    if (result.isFailure) return result;

    final funds = await safeRead(
      () async => Success(await _fundDao.getByWorkspaceUuid(workspaceUuid)),
    );
    if (funds.isFailure) return Failure(funds.errorOrNull!);

    await _syncService.enqueue(
      entityType: 'funds',
      entityUuid: '',
      action: action,
      payload: jsonEncode(
        funds.valueOrNull!.map((f) => FundFirestore.toFirestore(f)).toList(),
      ),
    );

    return result;
  }
}

final fundRepositoryProvider = Provider<FundRepository>((ref) {
  return FundRepository(
    ref.read(fundDaoProvider),
    ref.read(transactionFundDaoProvider),
    ref.read(syncServiceProvider),
  );
});
