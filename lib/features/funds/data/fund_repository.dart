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

class FundRepository extends BaseRepository<FundError> {
  final IsarService _isarService;
  final PreferencesService _prefs;

  static const _maxPercent = 100 * 100; // 100% в сотых долях

  FundRepository(this._isarService, this._prefs)
    : super(FundError.databaseError);

  Future<FundError?> create({
    required String name,
    required int percent,
  }) async {
    final workspaceUuid = _prefs.activeWorkspaceUuid;
    if (workspaceUuid == null) return FundError.emptyActiveWorkspace;

    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return FundError.emptyName;
    if (trimmedName.length > 50) return FundError.nameTooLong;
    if (percent < 0 || percent > _maxPercent) return FundError.percentOutOfRange;

    final List<Fund> fundsList = await _isarService.getFunds(workspaceId: workspaceUuid);
    int totalPercent = percent;
    for (var fund in fundsList) {
      totalPercent += fund.distributionPercent;
    }
    if (totalPercent != 100) return FundError.overallPercentNot100;

    return safeWrite(() async {
      await _isarService.putFund(Fund()
        ..uuid = const Uuid().v4()
        ..workspaceId = workspaceUuid
        ..name = trimmedName
        ..distributionPercent = percent
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now());
    });
  }
}

// Провайдер
final fundRepositoryProvider = Provider<FundRepository>((ref) {
  return FundRepository(
    ref.read(isarServiceProvider),
    ref.read(preferencesServiceProvider),
  );
});