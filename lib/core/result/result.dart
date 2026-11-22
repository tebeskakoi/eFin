import 'package:fintuck/core/error/app_error.dart';

sealed class ResultOf<T, E extends Object> {
  const ResultOf();

  T? get valueOrNull => switch (this) {
    ResultSuccess<T, E>(:final value) => value,
    ResultFailure<T, E>() => null,
  };

  E? get errorOrNull => switch (this) {
    ResultSuccess<T, E>() => null,
    ResultFailure<T, E>(:final error) => error,
  };

  bool get isSuccess => this is ResultSuccess<T, E>;
  bool get isFailure => this is ResultFailure<T, E>;

  R map<R>(R Function(T) f) => switch (this) {
    ResultSuccess<T, E>(:final value) => f(value),
    ResultFailure<T, E>(:final error) => throw error,
  };

  ResultOf<R, E> flatMap<R>(ResultOf<R, E> Function(T) f) => switch (this) {
    ResultSuccess<T, E>(:final value) => f(value),
    ResultFailure<T, E>(:final error) => ResultFailure<R, E>(error),
  };

  T getOrElse(T Function(E) onError) => switch (this) {
    ResultSuccess<T, E>(:final value) => value,
    ResultFailure<T, E>(:final error) => onError(error),
  };
}

final class ResultSuccess<T, E extends Object> extends ResultOf<T, E> {
  const ResultSuccess(this.value);
  final T value;
}

final class ResultFailure<T, E extends Object> extends ResultOf<T, E> {
  const ResultFailure(this.error);
  final E error;
}

typedef Result<T> = ResultOf<T, AppError>;
typedef Success<T> = ResultSuccess<T, AppError>;
typedef Failure<T> = ResultFailure<T, AppError>;
