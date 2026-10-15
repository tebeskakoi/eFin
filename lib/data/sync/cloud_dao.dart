import 'package:fintuck/data/local/database.dart';

abstract interface class CloudDao {
  Future<void> writeBatch(List<PendingOperation> ops);
}
