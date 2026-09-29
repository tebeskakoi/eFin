import 'package:efin/core/error/app_error.dart';
import 'package:efin/core/result.dart';

abstract class BaseRepository {
  const BaseRepository();

  /// Error returned when a local data operation cannot be completed.

  /// Executes a write operation and converts unexpected failures to [E].
  Future<AppError?> safeWrite(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (_) {
      return throw DatabaseError;
    }
  }

  /// Executes a read operation and converts unexpected failures to [Failure].
  Future<Result<T>> safeRead<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } catch (_) {
      return Failure<T>(DatabaseError());
    }
  }
}
