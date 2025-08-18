import 'package:simettrica/core/error/failures.dart';

/// Result type for clean architecture use cases
/// Represents either a successful result [T] or a [Failure]
abstract class Result<T> {
  const Result();

  /// Create a successful result
  factory Result.success(T value) = Success<T>;

  /// Create a failure result
  factory Result.failure(Failure failure) = Error<T>;

  /// Returns true if the result is successful
  bool get isSuccess => this is Success<T>;

  /// Returns true if the result is a failure
  bool get isFailure => this is Error<T>;

  /// Get the success value or null
  T? get value {
    if (this is Success<T>) {
      return (this as Success<T>).value;
    }
    return null;
  }

  /// Get the failure or null
  Failure? get failure {
    if (this is Error<T>) {
      return (this as Error<T>).failure;
    }
    return null;
  }

  /// Fold the result into a single type [R]
  R fold<R>(
    R Function(Failure failure) onFailure,
    R Function(T value) onSuccess,
  ) {
    if (this is Success<T>) {
      return onSuccess((this as Success<T>).value);
    } else {
      return onFailure((this as Error<T>).failure);
    }
  }

  /// Map the success value to another type
  Result<R> map<R>(R Function(T value) mapper) {
    if (this is Success<T>) {
      return Result.success(mapper((this as Success<T>).value));
    } else {
      return Result.failure((this as Error<T>).failure);
    }
  }

  /// Map the failure to another failure
  Result<T> mapFailure(Failure Function(Failure failure) mapper) {
    if (this is Error<T>) {
      return Result.failure(mapper((this as Error<T>).failure));
    } else {
      return this;
    }
  }
}

/// Successful result containing a value
class Success<T> extends Result<T> {
  final T value;
  const Success(this.value);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Success<T> && other.value == value;
  }

  @override
  int get hashCode => value.hashCode;
}

/// Error result containing a failure
class Error<T> extends Result<T> {
  final Failure failure;
  const Error(this.failure);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Error<T> && other.failure == failure;
  }

  @override
  int get hashCode => failure.hashCode;
}