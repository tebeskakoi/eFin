abstract class BaseRepository<E extends Enum> {
  final E databaseError;

  BaseRepository(this.databaseError);

  /// Оборачивает операцию записи в try/catch.
  /// Возвращает null при успехе или error при падении.
  Future<E?> safeWrite(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } catch (_) {
      return databaseError;
    }
  }
}