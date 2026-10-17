import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/data/local/database.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final activeUserProvider = StreamProvider<Result<User>>((ref) async* {
  final repo = ref.watch(userRepositoryProvider);
  yield* repo.watchActive();
});
