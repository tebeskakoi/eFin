import 'package:fintuck/core/result/result.dart';

enum AppLockError {
  wrongPin,
  blocked,
  verificationInProgress,
  biometricsUnavailable,
  biometricsAuthFailed,
  biometricsCannotEnable,
  biometricsEnableFailed,
}

typedef SecurityResult<T> = ResultOf<T, AppLockError>;
