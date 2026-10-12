import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:flutter/material.dart';

abstract class BaseRepository {
  const BaseRepository();

  Future<Result<AppError?>> safeWrite(Future<void> Function() action) async {
    try {
      await action();
      return const Success(null);
    } catch (e, st) {
      debugPrint('safeWrite failed: $e\n$st');
      return Failure(DatabaseError());
    }
  }

  Future<Result<T>> safeRead<T>(Future<Result<T>> Function() action) async {
    try {
      return await action();
    } catch (e, st) {
      debugPrint('safeRead failed: $e\n$st');
      return Failure<T>(DatabaseError());
    }
  }
}
