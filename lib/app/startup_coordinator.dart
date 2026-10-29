import 'dart:async';

import 'package:fintuck/core/network/connectivity_service.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/sessions/data/session_lifecycle_notifier.dart';
import 'package:fintuck/features/sessions/data/session_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class StartupCoordinator {
  StartupCoordinator(
    this._sessionLifecycleNotifier,
    this._syncService,
    this._authRepo,
    this._sessionRepo,
  );

  final SessionLifecycleNotifier _sessionLifecycleNotifier;
  final SyncService _syncService;
  final AuthRepository _authRepo;
  final SessionRepository _sessionRepo;

  Future<void> run() async {
    final user = _authRepo.currentFirebaseUser;
    if (user == null) return;

    if (!await _isSessionValid(user)) return;

    _sessionLifecycleNotifier.watch();

    unawaited(_sessionRepo.refreshSessionMeta());
    unawaited(_syncService.fullSync());
    unawaited(_syncService.startRealtimeSync());
  }

  Future<bool> _isSessionValid(User user) async {
    try {
      await user.getIdToken(true).timeout(const Duration(seconds: 5));
      return true;
    } on FirebaseAuthException catch (e) {
      const fatal = {
        'user-token-expired',
        'user-disabled',
        'user-not-found',
        'invalid-user-token',
      };
      if (fatal.contains(e.code)) {
        try {
          final r = await _authRepo.signOut();
          if (r.isFailure) {
            debugPrint('startup signOut failed: ${r.errorOrNull}');
          }
        } catch (err, st) {
          debugPrint('startup signOut threw: $err\n$st');
        }
        return false;
      }
      debugPrint('token refresh non-fatal: ${e.code}');
      return true;
    } catch (e, st) {
      debugPrint('getIdToken failed (network?): $e\n$st');
      return true;
    }
  }
}

final startupCoordinatorProvider = Provider<StartupCoordinator>((ref) {
  ref.read(connectivityServiceProvider);

  return StartupCoordinator(
    ref.read(sessionLifecycleProvider.notifier),
    ref.read(syncServiceProvider),
    ref.read(authRepositoryProvider),
    ref.read(sessionRepositoryProvider),
  );
});
