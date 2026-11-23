import 'package:fintuck/core/result/result.dart';

enum AppLockError {
  pinNotSet,
  wrongPin,
  blocked,
  verificationInProgress,
  biometricsUnavailable,
  biometricsAuthFailed,
  biometricsCannotEnable,
  biometricsEnableFailed,
}

typedef SecurityResult<T> = ResultOf<T, AppLockError>;
typedef SecuritySuccess<T> = ResultSuccess<T, AppLockError>;
typedef SecurityFailure<T> = ResultFailure<T, AppLockError>;
