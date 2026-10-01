import 'package:drift/drift.dart';
import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';
import 'package:efin/data/abc/enriched_fund.dart';
import 'package:efin/data/local/dao/fund_dao.dart';
import 'package:efin/data/local/dao/transaction_dao.dart';
import 'package:efin/data/local/database.dart';
import 'package:efin/data/local/database_providers.dart';
import 'package:efin/data/local/preferences/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class FundPercentUpdate {
  const FundPercentUpdate({required this.uuid, required this.percent});

  final String uuid;
  final int percent;
}

class FundRepository extends BaseRepository {
  static const _maxPercent = 100 * 100; // 100% в сотых долях
  static const _maxNameLength = 50;

  final FundDao _fundDao;
  final TransactionDao _transactionDao;
  final PreferencesService _prefs;

  FundRepository(this._fundDao, this._transactionDao, this._prefs);

  Future<Result<List<EnrichedFund>>> get({
    bool includeBalance = false,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(NoActiveWorkspace());
    }

    try {
      final funds = await _fundDao.getFundsByWorkspace(workspaceUuid);
      List<EnrichedFund> resultFunds = [];

      if (includeBalance) {
        final fundIds = funds.map((f) => f.uuid).toList();
        final transactionFunds = await _transactionDao.getTransactionFundsByFunds(fundIds);

        final balances = <String, int>{};
        for (final transactionFund in transactionFunds) {
          final fundId = transactionFund.fundId;
          balances[fundId] = (balances[fundId] ?? 0) + transactionFund.amount;
        }

        for (final fund in funds) {
          resultFunds.add(EnrichedFund(fund: fund, balance: balances[fund.uuid] ?? 0));
        }
      }

      return Success(resultFunds);
    } catch (_) {
      return const Failure(NoActiveWorkspace());
    }
  }

  Future<AppError?> create({
    required String name,
    required int percent,
    List<FundPercentUpdate> updates = const [],
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return NoActiveWorkspace();

    final trimmedName = name.trim();
    final validationError = _validateInput(name: trimmedName, percent: percent);
    if (validationError != null) return validationError;

    try {
      final existingFunds = await _fundDao.getFundsByWorkspace(workspaceUuid);
      final updatesByUuid = {
        for (final update in updates) update.uuid: update.percent,
      };
      final updateResult = _applyUpdates(
        funds: existingFunds,
        updates: updatesByUuid,
        newFundPercent: percent,
      );

      switch (updateResult) {
        case _FundUpdatesInvalid(:final error):
          return error;
        case _FundUpdatesApplied(:final funds, :final totalPercent):
          if (totalPercent != _maxPercent) {
            return InvalidTotalPercentage();
          }

          final now = DateTime.now();
          final newFund = FundsCompanion.insert(
            uuid: const Uuid().v4(),
            workspaceId: workspaceUuid,
            name: trimmedName,
            distributionPercent: Value(percent),
            createdAt: now,
            updatedAt: now
          );

          return await safeWrite(
            () => _fundDao.upsertFunds([...funds, newFund]),
          );
      }
    } catch (_) {
      return DatabaseError();
    }
  }

  Future<AppError?> edit({
    required String uuid,
    required String name,
    required int percent,
    List<FundPercentUpdate> updates = const [],
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return NoActiveWorkspace();

    final trimmedName = name.trim();
    final validationError = _validateInput(name: trimmedName, percent: percent);
    if (validationError != null) return validationError;

    try {
      final existingFunds = await _fundDao.getFundsByWorkspace(workspaceUuid);

      final targetIndex = existingFunds.indexWhere((f) => f.uuid == uuid);
      if (targetIndex == -1) return FundNotFound();
      final target = existingFunds[targetIndex];

      final updatesByUuid = {
        for (final update in updates) update.uuid: update.percent,
      };

      final otherFunds = existingFunds.where((f) => f.uuid != uuid).toList();
      final updateResult = _applyUpdates(
        funds: otherFunds,
        updates: updatesByUuid,
        newFundPercent: percent,
      );

      switch (updateResult) {
        case _FundUpdatesInvalid(:final error):
          return error;
        case _FundUpdatesApplied(:final funds, :final totalPercent):
          if (totalPercent != _maxPercent) {
            return InvalidTotalPercentage();
          }

          final now = DateTime.now();
          final updatedTarget = target.toCompanion(true).copyWith(
            name: Value(trimmedName),
            distributionPercent: Value(percent),
            updatedAt: Value(now),
          );

          return await safeWrite(
            () => _fundDao.upsertFunds([...funds, updatedTarget]),
          );
      }
    } catch (_) {
      return DatabaseError();
    }
  }

  Future<AppError?> createSeed() async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return NoActiveWorkspace();

    const initialFundSeeds = <_FundSeed>[
      _FundSeed('Жильё', 2500),
      _FundSeed('Продукты', 2000),
      _FundSeed('Транспорт', 1000),
      _FundSeed('Развлечения', 1500),
      _FundSeed('Здоровье', 500),
      _FundSeed('Одежда', 500),
      _FundSeed('Накопления', 2000),
    ];

    try {
      List<FundsCompanion> funds = [];
      final now = DateTime.now();
      for (final fundSeed in initialFundSeeds) {
        funds.add(
          FundsCompanion.insert(
            uuid: const Uuid().v4(),
            workspaceId: workspaceUuid,
            name: fundSeed.name,
            distributionPercent: Value(fundSeed.percent),
            createdAt: now,
            updatedAt: now
          )
        );
      }

      return await safeWrite(
        () => _fundDao.upsertFunds(funds),
      );
    } catch (_) {
      return DatabaseError();
    }
  }

  AppError? _validateInput({required String name, required int percent}) {
    if (name.isEmpty) return EmptyFundName();
    if (name.length > _maxNameLength) return FundNameTooLong();
    if (percent < 0 || percent > _maxPercent) {
      return PercentageOutOfRange();
    }
    return null;
  }

  _FundUpdatesResult _applyUpdates({
    required List<Fund> funds,
    required Map<String, int> updates,
    required int newFundPercent,
  }) {
    final now = DateTime.now();
    final updatedFunds = <FundsCompanion>[];
    int totalPercent = newFundPercent;

    for (final fund in funds) {
      final newPercent = updates[fund.uuid];

      if (newPercent == null || fund.distributionPercent == newPercent) {
        totalPercent += fund.distributionPercent;
        updatedFunds.add(fund.toCompanion(true));
        continue;
      }

      if (newPercent < 0 || newPercent > _maxPercent) {
        return const _FundUpdatesInvalid(PercentageOutOfRange());
      }

      updatedFunds.add(
        fund.toCompanion(true).copyWith(
          distributionPercent: Value(newPercent),
          updatedAt: Value(now)
        )
      );
      totalPercent += newPercent;
    }

    return _FundUpdatesApplied(funds: updatedFunds, totalPercent: totalPercent);
  }
}

class _FundSeed {
  const _FundSeed(this.name, this.percent);

  final String name;
  final int percent;
}

sealed class _FundUpdatesResult {
  const _FundUpdatesResult();
}

final class _FundUpdatesApplied extends _FundUpdatesResult {
  const _FundUpdatesApplied({required this.funds, required this.totalPercent});

  final List<FundsCompanion> funds;
  final int totalPercent;
}

final class _FundUpdatesInvalid extends _FundUpdatesResult {
  const _FundUpdatesInvalid(this.error);

  final AppError error;
}

final fundRepositoryProvider = Provider<FundRepository>((ref) {
  return FundRepository(
    ref.read(fundDaoProvider),
    ref.read(transactionDaoProvider),
    ref.read(preferencesServiceProvider),
  );
});
