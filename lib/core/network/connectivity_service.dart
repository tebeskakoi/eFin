import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:flutter/foundation.dart';

class ConnectivityService {
  ConnectivityService(this._syncService, [Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final SyncService _syncService;
  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  void start() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final hasConnection = results.any(
        (r) =>
            r == ConnectivityResult.wifi ||
            r == ConnectivityResult.mobile ||
            r == ConnectivityResult.ethernet ||
            r == ConnectivityResult.vpn,
      );

      if (hasConnection) {
        debugPrint('Network available, triggering sync');
        _syncService.syncNow();
      }
    });
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
