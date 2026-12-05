import 'dart:async';

import 'package:drift/drift.dart';
import 'package:fintuck/core/analytics/analytics.dart';
import 'package:fintuck/core/analytics/analytics_provider.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/daos/pending_operation_dao.dart';
import 'package:fintuck/data/local/daos/user_dao.dart';
import 'package:fintuck/data/local/daos/workspace_dao.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:fintuck/data/sync/firestore_cloud_dao.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/onboarding/data/onboarding_repository.dart';
import 'package:fintuck/features/sessions/data/session_lifecycle_notifier.dart';
import 'package:fintuck/features/sessions/data/session_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository extends BaseRepository {
  AuthRepository(
    super._appStateDao,
    this._analytics,
    this._cloudDao,
    this._syncService,
    this._pendingOperationDao,
    this._sessionLifecycleNotifier,
    this._userDao,
    this._workspaceDao,
    this._sessionRepo,
    this._onboardingRepo,
  );

  final Analytics _analytics;
  final CloudDao _cloudDao;
  final SyncService _syncService;
  final PendingOperationDao _pendingOperationDao;
  final SessionLifecycleNotifier _sessionLifecycleNotifier;
  final UserDao _userDao;
  final WorkspaceDao _workspaceDao;
  final SessionRepository _sessionRepo;
  final OnboardingRepository _onboardingRepo;

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;
  fb.User? get currentFirebaseUser => _auth.currentUser;

  bool _isSigningIn = false;
  bool _isSigningOut = false;

  Future<Result<AppError?>> signInWithGoogle({
    required List<({String name, int percent})> initialFunds,
  }) async {
    if (_isSigningIn) return const Success(null);
    _isSigningIn = true;

    final trace = FirebasePerformance.instance.newTrace('auth_google_sign_in');
    await trace.start();

    unawaited(
      _analytics.track(
        const AuthMethodChosen(method: AnalyticsAuthMethod.google),
      ),
    );

    try {
      await GoogleSignIn.instance.initialize();

      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) return Failure(AuthError());

      final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
      final firebaseUser = (await _auth.signInWithCredential(credential)).user;
      if (firebaseUser == null) return Failure(AuthError());

      final uid = firebaseUser.uid;

      if (await _cloudDao.hasCloudData(uid)) {
        unawaited(_analytics.track(const AuthSucceeded()));

        final downloadResult = await _syncService.downloadAllData(uid);
        if (downloadResult.isFailure) return downloadResult;
      } else {
        unawaited(_analytics.track(const UserRegistered()));

        final userResult = await safeRead(
          () => _userDao.getByEmptyFirebaseUid(),
        );
        if (userResult.isFailure) return Failure(userResult.errorOrNull!);
        final user = userResult.valueOrNull;

        if (user != null) {
          final wsResult = await safeRead(
            () => _workspaceDao.getByUserUuid(user.uuid),
          );
          if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
          final ws = wsResult.valueOrNull!.first;

          final result = await safeWrite(() async {
            await _userDao.updateByUuid(
              user.uuid,
              UsersCompanion(firebaseUid: Value(firebaseUser.uid)),
            );
            await appStateDao.setActiveUserUuid(user.uuid);
            await appStateDao.setActiveWorkspaceUuid(ws.uuid);
          });
          if (result.isFailure) return result;
        } else {
          final initializeResult = await _onboardingRepo.initializeNewUser(
            initialFunds: initialFunds,
            userName: googleUser.displayName,
            firebaseUid: firebaseUser.uid,
          );
          if (initializeResult.isFailure) return initializeResult;
        }

        await _syncService.pushAllLocalData();
      }

      unawaited(_syncService.startRealtimeSync());
      await _sessionRepo.registerSession();
      _sessionLifecycleNotifier.watch();

      FirebaseCrashlytics.instance.setUserIdentifier(uid);
      FirebaseCrashlytics.instance.setCustomKey('is_authenticated', true);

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
    } finally {
      _isSigningIn = false;
      await trace.stop();
    }
  }

  Future<Result<AppError?>> continueOffline({
    required List<({String name, int percent})> initialFunds,
  }) async {
    unawaited(
      _analytics.track(
        const AuthMethodChosen(method: AnalyticsAuthMethod.offline),
      ),
    );

    final activeUserResult = await safeRead(() => appStateDao.getActiveUser());
    if (activeUserResult.isFailure) {
      return Failure(activeUserResult.errorOrNull!);
    }
    if (activeUserResult.valueOrNull != null) {
      return Failure(ActiveUserAlreadyExists());
    }

    final offlineUserResult = await safeRead(
      () => _userDao.getByEmptyFirebaseUid(),
    );
    if (offlineUserResult.isFailure) {
      return Failure(offlineUserResult.errorOrNull!);
    }
    final offlineUser = offlineUserResult.valueOrNull;

    if (offlineUser != null) {
      final wsResult = await safeRead(
        () => _workspaceDao.getByUserUuid(offlineUser.uuid),
      );
      if (wsResult.isFailure) return Failure(wsResult.errorOrNull!);
      final ws = wsResult.valueOrNull!;
      if (ws.isEmpty) return Failure(WorkspacesNotFound());

      await safeWrite(() async {
        await appStateDao.setActiveUserUuid(offlineUser.uuid);
        await appStateDao.setActiveWorkspaceUuid(ws.first.uuid);
      });

      FirebaseCrashlytics.instance.setUserIdentifier('offline_user');
      FirebaseCrashlytics.instance.setCustomKey('is_authenticated', true);

      return const Success(null);
    }

    return _onboardingRepo.initializeNewUser(initialFunds: initialFunds);
  }

  Future<Result<AppError?>> signOut() async {
    if (_isSigningOut) return const Success(null);
    _isSigningOut = true;

    try {
      _sessionLifecycleNotifier.stop();

      final userResult = await safeRead(() => appStateDao.getActiveUser());
      if (userResult.isFailure) return Failure(userResult.errorOrNull!);
      final user = userResult.valueOrNull;
      if (user == null || user.firebaseUid == null) return const Success(null);

      final sessionUuidResult = await safeRead(
        () => appStateDao.getCurrentSessionUuid(),
      );
      if (sessionUuidResult.isFailure) {
        return Failure(sessionUuidResult.errorOrNull!);
      }
      final sessionUuid = sessionUuidResult.valueOrNull;

      if (sessionUuid != null) {
        try {
          await _cloudDao
              .revokeSession(user.firebaseUid!, sessionUuid)
              .timeout(const Duration(seconds: 5));
        } catch (e, st) {
          debugPrint(
            'Session revoke failed, continuing local sign-out: $e\n$st',
          );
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

      FirebaseCrashlytics.instance.setUserIdentifier('offline_user');
      FirebaseCrashlytics.instance.setCustomKey('is_authenticated', false);

      return const Success(null);
    } finally {
      _isSigningOut = false;
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(appStateDaoProvider),
    ref.read(analyticsProvider),
    ref.read(cloudDaoProvider),
    ref.read(syncServiceProvider),
    ref.read(pendingOperationDaoProvider),
    ref.read(sessionLifecycleProvider.notifier),
    ref.read(userDaoProvider),
    ref.read(workspaceDaoProvider),
    ref.read(sessionRepositoryProvider),
    ref.read(onboardingRepositoryProvider),
  );
});
