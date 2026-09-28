import 'package:efin/core/result.dart';
import 'package:efin/data/local/isar_service.dart';
import 'package:efin/data/local/models/fund.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

enum FundError {
  emptyName,
  nameTooLong,
  percentOutOfRange,
  emptyActiveWorkspace,
  overallPercentNot100,
  fundNotFound,
  databaseError,
}

class FundPercentUpdate {
  const FundPercentUpdate({required this.uuid, required this.percent});

  final String uuid;
  final int percent;
}

class FundRepository extends BaseRepository<FundError> {
  static const _maxPercent = 100 * 100; // 100% в сотых долях
  static const _maxNameLength = 50;

  final IsarService _isarService;
  final PreferencesService _prefs;

  FundRepository(this._isarService, this._prefs)
    : super(FundError.databaseError);

  Future<Result<List<Fund>>> get({
    bool includeBalance = false,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(FundError.emptyActiveWorkspace);
    }

    try {
      final funds = await _isarService.getFunds(workspaceId: workspaceUuid);

      if (includeBalance) {
        final fundIds = funds.map((f) => f.uuid).toList();
        final transactionFunds = await _isarService.getTransactionFunds(fundIds);

        final balances = <String, int>{};
        for (final transactionFund in transactionFunds) {
          final fundId = transactionFund.fundId;
          balances[fundId] = (balances[fundId] ?? 0) + transactionFund.amount;
        }

        for (final fund in funds) {
          fund.balance = balances[fund.uuid] ?? 0;
        }
      }

      return Success(funds);
    } catch (_) {
      return Failure(databaseError);
    }
  }

  Future<FundError?> create({
    required String name,
    required int percent,
    List<FundPercentUpdate> updates = const [],
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return FundError.emptyActiveWorkspace;

    final trimmedName = name.trim();
    final validationError = _validateInput(name: trimmedName, percent: percent);
    if (validationError != null) return validationError;

    try {
      final existingFunds = await _isarService.getFunds(
        workspaceId: workspaceUuid,
      );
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
            return FundError.overallPercentNot100;
          }

          final now = DateTime.now();
          final newFund = Fund()
            ..uuid = const Uuid().v4()
            ..workspaceId = workspaceUuid
            ..name = trimmedName
            ..distributionPercent = percent
            ..createdAt = now
            ..updatedAt = now;

          return await safeWrite(
            () => _isarService.putFunds([...funds, newFund]),
          );
      }
    } catch (_) {
      return databaseError;
    }
  }

  Future<FundError?> edit({
    required String uuid,
    required String name,
    required int percent,
    List<FundPercentUpdate> updates = const [],
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return FundError.emptyActiveWorkspace;

    final trimmedName = name.trim();
    final validationError = _validateInput(name: trimmedName, percent: percent);
    if (validationError != null) return validationError;

    try {
      final existingFunds = await _isarService.getFunds(
        workspaceId: workspaceUuid,
      );

      final targetIndex = existingFunds.indexWhere((f) => f.uuid == uuid);
      if (targetIndex == -1) return FundError.fundNotFound;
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
            return FundError.overallPercentNot100;
          }

          final now = DateTime.now();
          final updatedTarget = target.copyWith(
            name: trimmedName,
            distributionPercent: percent,
            updatedAt: now,
          );

          return await safeWrite(
            () => _isarService.putFunds([...funds, updatedTarget]),
          );
      }
    } catch (_) {
      return databaseError;
    }
  }

  Future<FundError?> createSeed() async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return FundError.emptyActiveWorkspace;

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
      List<Fund> funds = [];
      final now = DateTime.now();
      for (final fundSeed in initialFundSeeds) {
        funds.add(
          Fund()
            ..uuid =const Uuid().v4()
            ..workspaceId = workspaceUuid
            ..name = fundSeed.name
            ..distributionPercent = fundSeed.percent
            ..createdAt = now
            ..updatedAt = now
        );
      }

      return await safeWrite(
        () => _isarService.putFunds(funds),
      );
    } catch (_) {
      return databaseError;
    }
  }

  FundError? _validateInput({required String name, required int percent}) {
    if (name.isEmpty) return FundError.emptyName;
    if (name.length > _maxNameLength) return FundError.nameTooLong;
    if (percent < 0 || percent > _maxPercent) {
      return FundError.percentOutOfRange;
    }
    return null;
  }

  _FundUpdatesResult _applyUpdates({
    required List<Fund> funds,
    required Map<String, int> updates,
    required int newFundPercent,
  }) {
    final now = DateTime.now();
    final updatedFunds = <Fund>[];
    int totalPercent = newFundPercent;

    for (final fund in funds) {
      final newPercent = updates[fund.uuid];

      if (newPercent == null || fund.distributionPercent == newPercent) {
        totalPercent += fund.distributionPercent;
        updatedFunds.add(fund);
        continue;
      }

      if (newPercent < 0 || newPercent > _maxPercent) {
        return const _FundUpdatesInvalid(FundError.percentOutOfRange);
      }

      updatedFunds.add(
        fund.copyWith(distributionPercent: newPercent, updatedAt: now),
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

  final List<Fund> funds;
  final int totalPercent;
}

final class _FundUpdatesInvalid extends _FundUpdatesResult {
  const _FundUpdatesInvalid(this.error);

  final FundError error;
}

final fundRepositoryProvider = Provider<FundRepository>((ref) {
  return FundRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});
