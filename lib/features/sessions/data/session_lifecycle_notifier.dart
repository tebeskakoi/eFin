import 'dart:async';

import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/features/auth/data/auth_repository.dart';
import 'package:fintuck/features/sessions/data/session_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionLifecycleNotifier extends Notifier<void> {
  StreamSubscription<Result<SessionStatus>>? _sub;
  bool _signingOut = false;

  @override
  void build() {
    ref.onDispose(() {
      _sub?.cancel();
      _sub = null;
    });
  }

  void watch() {
    _sub?.cancel();
    _signingOut = false;
    _sub = ref
        .read(sessionRepositoryProvider)
        .watchCurrentSessionStatus()
        .where((r) => r.valueOrNull == SessionStatus.revoked)
        .take(1)
        .listen(
          (_) => _onRevoked(),
          onError: (e, st) => debugPrint('session watch error: $e\n$st'),
        );
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
  }

  Future<void> _onRevoked() async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      final result = await ref.read(authRepositoryProvider).signOut();
      if (result.isFailure) {
        debugPrint('auto sign-out failed: ${result.errorOrNull}');
      }
    } finally {
      _signingOut = false;
    }
  }
}

final sessionLifecycleProvider =
    NotifierProvider<SessionLifecycleNotifier, void>(
      SessionLifecycleNotifier.new,
    );
