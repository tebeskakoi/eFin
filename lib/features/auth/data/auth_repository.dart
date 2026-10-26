import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/pending_operation_dao.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:fintuck/data/sync/firestore_cloud_dao.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/sessions/data/session_lifecycle_notifier.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository extends BaseRepository {
  AuthRepository(
    super._appStateDao,
    this._cloudDao,
    this._syncService,
    this._pendingOperationDao,
    this._sessionLifecycleNotifier,
    this._userDao,
    this._userRepo,
  );

  final CloudDao _cloudDao;
  final SyncService _syncService;
  final PendingOperationDao _pendingOperationDao;
  final SessionLifecycleNotifier _sessionLifecycleNotifier;
  final UserDao _userDao;
  final UserRepository _userRepo;

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;
  fb.User? get currentFirebaseUser => _auth.currentUser;

  Future<Result<AppError?>> signInWithGoogle() async {
    try {
      await GoogleSignIn.instance.initialize();

      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) return Failure(AuthError());

      final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
      final firebaseUser = (await _auth.signInWithCredential(credential)).user;
      if (firebaseUser == null) return Failure(AuthError());

      final userResult = await _userRepo.create(firebaseUid: firebaseUser.uid);
      if (userResult.isFailure) return Failure(userResult.errorOrNull!);

      return const Success(null);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Success(null);
      }
      debugPrint('Google sign-in: ${e.code} — ${e.description}');
      return Failure(AuthError());
    } catch (e, st) {
      debugPrint('signInWithGoogle failed: $e\n$st');
      return Failure(AuthError());
    }
  }

  Future<Result<AppError?>> signOut() async {
    _sessionLifecycleNotifier.stop();

    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);
    final user = userResult.valueOrNull;
    if (user == null || user.firebaseUid == null) return const Success(null);

    final sessionUuidResult = await safeRead(() => appStateDao.getCurrentSessionUuid());
    if (sessionUuidResult.isFailure) return Failure(sessionUuidResult.errorOrNull!);
    final sessionUuid = sessionUuidResult.valueOrNull;

    if (sessionUuid != null) {
      try {
        await _cloudDao
          .revokeSession(user.firebaseUid!, sessionUuid)
          .timeout(const Duration(seconds: 5));
      } catch (e, st) {
        debugPrint('Session revoke failed, continuing local sign-out: $e\n$st');
      }
    }

    final result = await safeWrite(() async {
      await _userDao.deleteByUuid(user.uuid);
      await appStateDao.setCurrentSessionUuid(null);
      await appStateDao.setLastSyncAt(null);
      await _pendingOperationDao.deleteAll();
    });
    if (result.isFailure) return result;

    await _auth.signOut();
    _syncService.dispose();

    return const Success(null);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(appStateDaoProvider),
    ref.read(cloudDaoProvider),
    ref.read(syncServiceProvider),
    ref.read(pendingOperationDaoProvider),
    ref.read(sessionLifecycleProvider.notifier),
    ref.read(userDaoProvider),
    ref.read(userRepositoryProvider),
  );
});
