import 'failures.dart';

/// Simple result type for use cases and repositories.
/// Avoids throwing exceptions and makes error handling explicit.
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class ErrorResult<T> extends Result<T> {
  final Failure failure;
  const ErrorResult(this.failure);
}

