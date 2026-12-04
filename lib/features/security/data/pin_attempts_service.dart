import 'package:fintuck/features/security/domain/security_constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinAttemptsService {
  PinAttemptsService(this._storage);

  final FlutterSecureStorage _storage;

  static const _attemptsKey = 'pin_failed_attempts';
  static const _blockedUntilKey = 'pin_blocked_until';

  Future<int> getFailedAttempts() async {
    try {
      final raw = await _storage.read(key: _attemptsKey);
      return int.tryParse(raw ?? '') ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<DateTime?> getBlockedUntil() async {
    try {
      final raw = await _storage.read(key: _blockedUntilKey);
      if (raw == null) return null;

      final ms = int.tryParse(raw);
      if (ms == null) return null;

      final dt = DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      if (dt.isBefore(DateTime.now().toUtc())) {
        await _storage.delete(key: _blockedUntilKey);
        return null;
      }
      return dt.toLocal();
    } catch (_) {
      return null;
    }
  }

  Future<void> registerFailedAttempt() async {
    final attempts = (await getFailedAttempts()) + 1;
    await _storage.write(key: _attemptsKey, value: attempts.toString());

    if (attempts >= SecurityConstants.maxAttemptsBeforeBlock) {
      final duration = _blockDurationFor(attempts);
      final until = DateTime.now().toUtc().add(duration);
      await _storage.write(
        key: _blockedUntilKey,
        value: until.millisecondsSinceEpoch.toString(),
      );
    }
  }

  Future<void> resetAttempts() async {
    await _storage.delete(key: _attemptsKey);
    await _storage.delete(key: _blockedUntilKey);
  }

  Duration _blockDurationFor(int attempts) {
    final exp = (attempts - SecurityConstants.maxAttemptsBeforeBlock).clamp(
      0,
      10,
    );
    final duration = SecurityConstants.baseBlockDuration * (1 << exp);
    return duration.compareTo(SecurityConstants.maxBlockDuration) > 0
        ? SecurityConstants.maxBlockDuration
        : duration;
  }
}
