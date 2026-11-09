import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:fintuck/core/constants/app_info.dart';
import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/repositories/base_repository.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/database_providers.dart';
import 'package:fintuck/data/sync/cloud_dao.dart';
import 'package:fintuck/data/sync/firestore_cloud_dao.dart';
import 'package:fintuck/features/sessions/data/session_lifecycle_notifier.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_info/network_info.dart';
import 'package:uuid/uuid.dart';

enum SessionStatus { active, revoked }

class SessionRepository extends BaseRepository {
  SessionRepository(
    super._appStateDao,
    this._cloudDao,
    this._sessionLifecycleNotifier,
  );

  final CloudDao _cloudDao;
  final SessionLifecycleNotifier _sessionLifecycleNotifier;

  Stream<Result<SessionStatus>> watchCurrentSessionStatus() async* {
    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) {
      yield Failure(userResult.errorOrNull!);
      return;
    }
    final user = userResult.valueOrNull;
    if (user == null || user.firebaseUid == null) return;

    final sessionUuidResult = await safeRead(
      () => appStateDao.getCurrentSessionUuid(),
    );
    if (sessionUuidResult.isFailure) {
      yield Failure(sessionUuidResult.errorOrNull!);
      return;
    }
    final sessionUuid = sessionUuidResult.valueOrNull;
    if (sessionUuid == null) return;

    yield* _cloudDao.watchSession(user.firebaseUid!, sessionUuid).map((data) {
      if (data == null) return const Success(SessionStatus.revoked);
      if (data['revoked_at'] != null ||
          (data['expires_at'] as Timestamp).toDate().isBefore(DateTime.now()) ||
          data['build_number'] == null) {
        return const Success(SessionStatus.revoked);
      }
      return const Success(SessionStatus.active);
    }).distinct();
  }

  Future<Result<AppError?>> registerSession() async {
    logAction('Register session');

    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);
    final user = userResult.valueOrNull;
    if (user == null) return Failure(ActiveUserNotFound());
    if (user.firebaseUid == null) return Failure(ActiveUserOffline());

    final sessionUuidResult = await safeRead(
      () => appStateDao.getCurrentSessionUuid(),
    );
    if (sessionUuidResult.isFailure) {
      return Failure(sessionUuidResult.errorOrNull!);
    }
    if (sessionUuidResult.valueOrNull != null) {
      return Failure(SessionAlreadyExists());
    }

    final now = DateTime.now();
    final deviceInfo = DeviceInfoPlugin();
    final rawLocal = Platform.localeName;

    String? deviceId;
    String? deviceName;
    String? osVersion;

    if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceId = iosInfo.identifierForVendor;
      deviceName = iosInfo.name;
      osVersion = iosInfo.systemVersion;
    } else if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceId = androidInfo.id;
      deviceName = androidInfo.model;
      osVersion = androidInfo.version.release;
    }

    final uuid = const Uuid().v4();
    await _cloudDao.setSession(user.firebaseUid!, uuid, {
      'uuid': uuid,
      'user_uuid': user.uuid,
      'device_id': deviceId,
      'device_name': deviceName,
      'platform': Platform.operatingSystem,
      'os_version': osVersion,
      'app_version': '${AppInfo.version}+${AppInfo.buildNumber}',
      'build_number': AppInfo.buildNumber,
      'ip_address': await _tryGetIp(),
      'user_agent': [
        deviceName,
        osVersion,
      ].whereType<String>().where((s) => s.isNotEmpty).join(' '),
      'push_token': await _tryGetPushToken(),
      'language': rawLocal.isEmpty || rawLocal == 'und'
          ? 'ru'
          : rawLocal.split('_').first,
      'last_active_at': Timestamp.fromDate(now),
      'expires_at': Timestamp.fromDate(now.add(const Duration(days: 30))),
      'created_at': FieldValue.serverTimestamp(),
    });

    await appStateDao.setCurrentSessionUuid(uuid);
    _sessionLifecycleNotifier.watch();

    return const Success(null);
  }

  Future<Result<AppError?>> refreshSessionMeta() async {
    logAction('Refresh session');

    final userResult = await safeRead(() => appStateDao.getActiveUser());
    if (userResult.isFailure) return Failure(userResult.errorOrNull!);
    final user = userResult.valueOrNull;
    if (user == null) return Failure(ActiveUserNotFound());
    if (user.firebaseUid == null) return Failure(ActiveUserOffline());

    final sessionUuidResult = await safeRead(
      () => appStateDao.getCurrentSessionUuid(),
    );
    if (sessionUuidResult.isFailure) {
      return Failure(sessionUuidResult.errorOrNull!);
    }
    final sessionUuid = sessionUuidResult.valueOrNull;
    if (sessionUuid == null) return Failure(CurrentSessionNotFound());

    final now = DateTime.now();
    final deviceInfo = DeviceInfoPlugin();

    String? deviceName;
    String? osVersion;

    if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceName = iosInfo.name;
      osVersion = iosInfo.systemVersion;
    } else if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceName = androidInfo.model;
      osVersion = androidInfo.version.release;
    }

    await _cloudDao.setSession(user.firebaseUid!, sessionUuid, {
      'os_version': osVersion,
      'app_version': '${AppInfo.version}+${AppInfo.buildNumber}',
      'user_agent': [
        deviceName,
        osVersion,
      ].whereType<String>().where((s) => s.isNotEmpty).join(' '),
      'push_token': await _tryGetPushToken(),
      'last_active_at': Timestamp.fromDate(now),
      'expires_at': Timestamp.fromDate(now.add(const Duration(days: 30))),
    });

    return const Success(null);
  }

  Future<String?> _tryGetIp() async {
    try {
      return await NetworkInfo.getPublicIp().timeout(
        const Duration(seconds: 5),
      );
    } catch (e) {
      debugPrint('getPublicIp failed: $e');
      return null;
    }
  }

  Future<String?> _tryGetPushToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (e) {
      debugPrint('getToken failed: $e');
      return null;
    }
  }
}

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  return SessionRepository(
    ref.read(appStateDaoProvider),
    ref.read(cloudDaoProvider),
    ref.read(sessionLifecycleProvider.notifier),
  );
});
