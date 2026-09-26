import 'package:efin/core/result.dart';

abstract class BaseRepository<E extends Enum> {
  const BaseRepository(this.databaseError);

  /// Error returned when a local data operation cannot be completed.
  final E databaseError;

  /// Executes a write operation and converts unexpected failures to [E].
  Future<E?> safeWrite(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (_) {
      return databaseError;
    }
  }

  /// Executes a read operation and converts unexpected failures to [Failure].
  Future<Result<T>> safeRead<T>(Future<T> Function() action) async {
    try {
      return Success<T>(await action());
    } catch (_) {
      return Failure<T>(databaseError);
    }
  }
}
