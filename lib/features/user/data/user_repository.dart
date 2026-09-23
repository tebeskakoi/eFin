import 'dart:math';

import 'package:efin/data/local/models/user.dart';
import 'package:efin/data/repositories/base_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../data/local/isar_service.dart';

enum UserError {
  tooManyUsers,
  databaseError,
}

class UserRepository extends BaseRepository<UserError> {
  final IsarService _isarService;

  UserRepository(this._isarService)
    : super(UserError.databaseError);

  Future<User?> getCurrentUser() async {
    return _isarService.getUser(0);
  }

  Future<UserError?> create() async {
    final currentUser = await _isarService.getUser(0);
    if (currentUser != null) return UserError.tooManyUsers;

    return safeWrite(() async {
      await _isarService.putUser(User()
        ..id = 0
        ..uuid = const Uuid().v4()
        ..tag = _randomTag()
        ..createdAt = DateTime.now()
        ..updatedAt = DateTime.now());
    });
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

// Провайдер
final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(
    ref.read(isarServiceProvider),
  );
});