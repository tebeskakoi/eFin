import 'package:fintuck/features/security/domain/pin_hasher.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinService {
  PinService(this._storage);

  final FlutterSecureStorage _storage;

  static const _pinHashKey = 'security_pin_hash';
  static const _biometricKey = 'security_biometric_enabled';

  Future<bool> hasPin() async {
    try {
      return await _storage.containsKey(key: _pinHashKey);
    } catch (_) {
      return false;
    }
  }

  Future<void> setPin(String pin) async {
    final hash = await PinHasher.hash(pin);
    await _storage.write(key: _pinHashKey, value: hash);
  }

  Future<bool> verifyPin(String pin) async {
    try {
      final savedHash = await _storage.read(key: _pinHashKey);
      if (savedHash == null) return false;

      final ok = await PinHasher.verify(pin, savedHash);
      if (ok && PinHasher.needsRehash(savedHash)) await setPin(pin);

      return ok;
    } catch (_) {
      return false;
    }
  }

  Future<void> removePin() async {
    await _storage.delete(key: _pinHashKey);
    await _storage.delete(key: _biometricKey);
  }

  Future<bool> isBiometricEnabled() async {
    try {
      final value = await _storage.read(key: _biometricKey);
      return value == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> setBiometricEnabled(bool enabled) =>
      _storage.write(key: _biometricKey, value: enabled.toString());
}
