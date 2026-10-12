import 'package:fintuck/core/error/app_error.dart';

sealed class Result<T> {
  const Result();

  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Failure<T>() => null,
      };

  AppError? get errorOrNull => switch (this) {
        Success<T>() => null,
        Failure<T>(:final error) => error,
      };

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  R map<R>(R Function(T) f) => switch (this) {
        Success<T>(:final value) => f(value),
        Failure<T>(:final error) => throw error,
      };

  Result<R> flatMap<R>(Result<R> Function(T) f) => switch (this) {
        Success<T>(:final value) => f(value),
        Failure<T>(:final error) => Failure<R>(error),
      };

  T getOrElse(T Function(Object) onError) => switch (this) {
        Success<T>(:final value) => value,
        Failure<T>(:final error) => onError(error),
      };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final AppError error;
}
