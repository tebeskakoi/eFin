import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinService {
  PinService(this._storage);

  final FlutterSecureStorage _storage;

  static const _pinKey = 'user_pin_hash';

  Future<void> setPin(String pin) =>
      _storage.write(key: _pinKey, value: _hash(pin));

  Future<bool> verifyPin(String inputPin) async {
    final savedHash = await _storage.read(key: _pinKey);
    return savedHash != null && savedHash == _hash(inputPin);
  }

  Future<void> removePin() =>
      _storage.delete(key: _pinKey);

  Future<bool> hasPin() async {
    final savedHash = await _storage.read(key: _pinKey);
    return savedHash != null;
  }

  String _hash(String pin) {
    final saltedPin = 'fintuck_secure_salt_$pin';
    final bytes = utf8.encode(saltedPin);
    return sha256.convert(bytes).toString();
  }
}

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final pinServiceProvider = Provider<PinService>((ref) {
  return PinService(ref.watch(secureStorageProvider));
});
