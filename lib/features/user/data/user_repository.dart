import 'dart:math';

import 'package:efin/core/error/app_error.dart';
import 'package:efin/data/local/data_source/local_data_source.dart';
import 'package:efin/data/local/models/user.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class UserRepository extends BaseRepository {
  final LocalDataSource _isarService;

  UserRepository(this._isarService);

  Future<bool> hasCurrentUser() async {
    return _isarService.hasUserById(0);
  }

  Future<AppError?> create() async {
    try {
      final hasUser = await hasCurrentUser();
      if (!hasUser) return UserAlreadyExists();

      final now = DateTime.now();
      return await safeWrite(
        () => _isarService.putUser(
          User()
            ..id = 0
            ..uuid = const Uuid().v4()
            ..tag = _randomTag()
            ..createdAt = now
            ..updatedAt = now,
        ),
      );
    } catch (_) {
      return DatabaseError();
    }
  }

  String _randomTag() {
    const letters = 'abcdefghijklmnopqrstuvwxyz';
    const lettersAndDigits = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();

    final first = letters[random.nextInt(letters.length)];
    final rest = List.generate(
      11,
      (_) => lettersAndDigits[random.nextInt(lettersAndDigits.length)],
    ).join();

    return '$first$rest';
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.read(isarServiceProvider));
});
