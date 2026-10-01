import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';
import 'package:flutter/material.dart';

abstract class BaseRepository {
  const BaseRepository();

  /// Error returned when a local data operation cannot be completed.

  /// Executes a write operation and converts unexpected failures to [E].
  Future<AppError?> safeWrite(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (e, st) {
      debugPrint('create transaction failed: $e\n$st');
      return throw DatabaseError;
    }
  }

  /// Executes a read operation and converts unexpected failures to [Failure].
  Future<Result<T>> safeRead<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } catch (e, st) {
      debugPrint('create transaction failed: $e\n$st');
      return Failure<T>(DatabaseError());
    }
  }
}
