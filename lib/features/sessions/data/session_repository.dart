import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:fintuck/data/sync/firestore_cloud_dao.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SessionStatus { active, revoked }

class SessionRepository extends BaseRepository {
  SessionRepository(
    super._appStateDao,
    this._cloudDao,
  );

  final CloudDao _cloudDao;

  Stream<Result<SessionStatus>> watchCurrentSessionStatus() async* {
    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) {yield Failure(userResult.errorOrNull!); return;}
    final user = userResult.valueOrNull;
    if (user == null || user.firebaseUid == null) return;

    final sessionUuidResult = await safeRead(() => appStateDao.getCurrentSessionUuid());
    if (sessionUuidResult.isFailure) {yield Failure(sessionUuidResult.errorOrNull!); return;}
    final sessionUuid = sessionUuidResult.valueOrNull;
    if (sessionUuid == null) return;

    yield* _cloudDao.watchSession(user.firebaseUid!, sessionUuid).map((data) {
      if (data == null) return const Success(SessionStatus.revoked);
      if (data['revokedAt'] != null) return const Success(SessionStatus.revoked);
      return const Success(SessionStatus.active);
    }).distinct();
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(
    ref.read(appStateDaoProvider),
    ref.read(cloudDaoProvider),
  );
});
