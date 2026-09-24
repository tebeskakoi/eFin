import 'package:efin/core/result.dart';
import 'package:efin/data/local/preferences_service.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/local/isar_service.dart';
import '../../../data/local/models/fund.dart';

enum FundError {
  emptyName,
  nameTooLong,
  percentOutOfRange,
  emptyActiveWorkspace,
  overallPercentNot100,
  databaseError,
}

class FundPercentUpdate {
  final String uuid;
  final int percent;
  const FundPercentUpdate({required this.uuid, required this.percent});
}

class FundRepository extends BaseRepository<FundError> {
  static const _maxPercent = 100 * 100; // 100% в сотых долях
  static const _maxNameLength = 50;

  final IsarService _isarService;
  final PreferencesService _prefs;

  FundRepository(this._isarService, this._prefs)
      : super(FundError.databaseError);
  
  Future<Result<List<Fund>>> get() async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) {
      return const Failure(FundError.emptyActiveWorkspace);
    }

    try {
      final funds = await _isarService.getFunds(workspaceId: workspaceUuid);
      return Success(funds);
    } catch (e) {
      return const Failure(FundError.databaseError);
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

    final fundsList = await _isarService.getFunds(workspaceId: workspaceUuid);
    final updatesMap = {for (final u in updates) u.uuid: u.percent};

    final result = _applyUpdates(
      funds: fundsList,
      updates: updatesMap,
      newFundPercent: percent,
    );
    if (result.error != null) return result.error;

    if (result.totalPercent != _maxPercent) {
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

    return safeWrite(() async {
      await _isarService.putFunds([...result.funds, newFund]);
    });
  }

  // ─── Валидация входных данных ─────────────────

  FundError? _validateInput({
    required String name,
    required int percent,
  }) {
    if (name.isEmpty) return FundError.emptyName;
    if (name.length > _maxNameLength) return FundError.nameTooLong;
    if (percent < 0 || percent > _maxPercent) return FundError.percentOutOfRange;
    return null;
  }

  // ─── Применение обновлений к существующим фондам ─

  _ApplyResult _applyUpdates({
    required List<Fund> funds,
    required Map<String, int> updates,
    required int newFundPercent,
  }) {
    final now = DateTime.now();
    final editFunds = <Fund>[];
    int totalPercent = newFundPercent;

    for (final fund in funds) {
      final newPercent = updates[fund.uuid];

      if (newPercent == null || fund.distributionPercent == newPercent) {
        // Без изменений
        totalPercent += fund.distributionPercent;
        editFunds.add(fund);
        continue;
      }

      // Проверяем корректность нового процента
      if (newPercent < 0 || newPercent > _maxPercent) {
        return _ApplyResult.error(FundError.percentOutOfRange);
      }

      // Обновляем поля
      editFunds.add(fund.copyWith(
        distributionPercent: newPercent,
        updatedAt: now,
      ));
      totalPercent += newPercent;
    }

    return _ApplyResult.success(funds: editFunds, totalPercent: totalPercent);
  }
}

// ─── Вспомогательный класс для результата ─────────

class _ApplyResult {
  final List<Fund> funds;
  final int totalPercent;
  final FundError? error;

  const _ApplyResult._({
    this.funds = const [],
    this.totalPercent = 0,
    this.error,
  });

  factory _ApplyResult.success({
    required List<Fund> funds,
    required int totalPercent,
  }) =>
      _ApplyResult._(funds: funds, totalPercent: totalPercent);

  factory _ApplyResult.error(FundError error) =>
      _ApplyResult._(error: error);
}

// ─── Провайдер ─────────────────────────────────────

final fundRepositoryProvider = Provider<FundRepository>((ref) {
  return FundRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});