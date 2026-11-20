import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurityStorage {
  SecurityStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _pinHashKey = 'security_pin_hash';
  static const _settingsKey = 'security_settings';

  Future<String?> readPinHash() =>
      _storage.read(key: _pinHashKey);

  Future<void> writePinHash(String hash) =>
      _storage.write(
        key: _pinHashKey,
        value: hash,
      );

  Future<void> deletePinHash() =>
      _storage.delete(key: _pinHashKey);

  Future<String?> readSettings() =>
      _storage.read(key: _settingsKey);

  Future<void> writeSettings(String value) =>
      _storage.write(
        key: _settingsKey,
        value: value,
      );

  Future<void> deleteSettings() =>
      _storage.delete(key: _settingsKey);

  Future<void> clear() async {
    await _storage.delete(key: _pinHashKey);
    await _storage.delete(key: _settingsKey);
  }
}
