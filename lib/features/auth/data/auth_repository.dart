import 'package:fintuck/core/error/app_error.dart';
import 'package:fintuck/core/result/result.dart';
import 'package:fintuck/features/user/data/user_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  AuthRepository(this._userRepo);

  final UserRepository _userRepo;

  fb.FirebaseAuth get _auth => fb.FirebaseAuth.instance;
  fb.User? get currentFirebaseUser => _auth.currentUser;

  Future<Result<AppError?>> signInWithGoogle() async {
    try {
      await GoogleSignIn.instance.initialize();

      final googleUser = await GoogleSignIn.instance.authenticate();
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) return Failure(AuthError());

      final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
      final firebaseUser = (await _auth.signInWithCredential(credential)).user;
      if (firebaseUser == null) return Failure(AuthError());

      final userResult = await _userRepo.create(firebaseUid: firebaseUser.uid);
      if (userResult.isFailure) return Failure(userResult.errorOrNull!);

      return const Success(null);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const Success(null);
      }
      debugPrint('Google sign-in: ${e.code} — ${e.description}');
      return Failure(AuthError());
    } catch (e, st) {
      debugPrint('signInWithGoogle failed: $e\n$st');
      return Failure(AuthError());
    }
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.read(userRepositoryProvider)),
);
