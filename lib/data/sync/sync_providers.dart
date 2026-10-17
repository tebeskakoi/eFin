import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/sync/sync_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final pendingOperationCountProvider = StreamProvider<Result<int>>((ref) async* {
  final syncService = ref.watch(syncServiceProvider);
  yield* syncService.watchCount();
});
