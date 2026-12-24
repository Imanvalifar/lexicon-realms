import '../error/failures.dart';

/// A lightweight, zero-dependency sealed Result monad.
///
/// Forces callers to handle both success and failure branches explicitly.
sealed class Result<T> {
  const Result();

  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(Failure failure) = ErrorResult<T>;

  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    final self = this;
    if (self is Success<T>) return onSuccess(self.data);
    if (self is ErrorResult<T>) return onFailure(self.failure);
    throw StateError('Unknown Result subtype: $runtimeType');
  }

  T? get dataOrNull => fold<T?>(onSuccess: (d) => d, onFailure: (_) => null);

  Failure? get failureOrNull =>
      fold<Failure?>(onSuccess: (_) => null, onFailure: (f) => f);

  bool get isSuccess => this is Success<T>;
}

final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

final class ErrorResult<T> extends Result<T> {
  const ErrorResult(this.failure);
  final Failure failure;
}
