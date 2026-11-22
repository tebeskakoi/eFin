import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/material.dart';

abstract final class PinHasher {
  static const int _memory = 19456;
  static const int _iterations = 2;
  static const int _parallelism = 1;
  static const int _saltLength = 16;
  static const int _hashLength = 32;

  static const String _kdfAlgorithm = 'argon2id';
  static const String _version = '1';
  static const String _separator = r'$';
  static const int _partCount = 7;

  static Future<String> hash(String pin) =>
      Isolate.run(() => _hashWorker(pin));

  static Future<bool> verify({
    required String pin,
    required String encodedHash,
  }) =>
      Isolate.run(
        () => _verifyWorker(pin: pin, encodedHash: encodedHash),
      );

  static bool needsRehash(String encodedHash) {
    final parts = encodedHash.split(_separator);
    return parts.length != _partCount || parts[1] != _version;
  }

  static Future<String> _hashWorker(String pin) async {
    final random = Random.secure();
    final salt = List<int>.generate(_saltLength, (_) => random.nextInt(256));

    final hashBytes = await _deriveHashBytes(
      pin: pin,
      salt: salt,
      memory: _memory,
      iterations: _iterations,
      parallelism: _parallelism,
    );

    return [
      _kdfAlgorithm,
      _version,
      _memory.toString(),
      _iterations.toString(),
      _parallelism.toString(),
      base64Encode(salt),
      base64Encode(hashBytes),
    ].join(_separator);
  }

  static Future<bool> _verifyWorker({
    required String pin,
    required String encodedHash,
  }) async {
    try {
      final parts = encodedHash.split(_separator);
      if (parts.length != _partCount) return false;
      if (parts[0] != _kdfAlgorithm) return false;
      if (parts[1] != _version) return false;

      final memory = int.parse(parts[2]);
      final iterations = int.parse(parts[3]);
      final parallelism = int.parse(parts[4]);
      final salt = base64Decode(parts[5]);
      final expectedHash = base64Decode(parts[6]);

      if (salt.length != _saltLength || expectedHash.length != _hashLength) {
        return false;
      }

      final actualHash = await _deriveHashBytes(
        pin: pin,
        salt: salt,
        memory: memory,
        iterations: iterations,
        parallelism: parallelism,
      );

      if (actualHash.length != expectedHash.length) return false;

      var difference = 0;
      for (var i = 0; i < actualHash.length; i++) {
        difference |= actualHash[i] ^ expectedHash[i];
      }

      return difference == 0;
    } catch (e, st) {
      debugPrint('PinHasher.verify failed: $e\n$st');
      return false;
    }
  }

  static Future<List<int>> _deriveHashBytes({
    required String pin,
    required List<int> salt,
    required int memory,
    required int iterations,
    required int parallelism,
  }) async {
    final algorithm = Argon2id(
      memory: memory,
      iterations: iterations,
      parallelism: parallelism,
      hashLength: _hashLength,
    );

    final secretKey = await algorithm.deriveKey(
      secretKey: SecretKey(utf8.encode(pin)),
      nonce: salt,
    );

    return secretKey.extractBytes();
  }
}
