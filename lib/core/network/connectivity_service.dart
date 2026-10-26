import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityService {
  ConnectivityService(this._syncService);

  final SyncService _syncService;

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _sub;

  void start() {
    _sub = _connectivity.onConnectivityChanged.listen((results) async {
      final hasConnection = results.any(
        (r) =>
            r == ConnectivityResult.wifi ||
            r == ConnectivityResult.mobile ||
            r == ConnectivityResult.ethernet ||
            r == ConnectivityResult.vpn,
      );

      if (!hasConnection) return;
      try {
        await _syncService.fullSync();
      } catch (e, st) {
        debugPrint('fullSync failed: $e\n$st');
      }
    });
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService(ref.read(syncServiceProvider));
  service.start();
  ref.onDispose(() async {
    try {
      await service.dispose();
    } catch (e, st) {
      debugPrint('connectivity dispose failed: $e\n$st');
    }
  });
  return service;
});
