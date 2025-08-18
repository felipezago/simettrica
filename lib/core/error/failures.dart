/// Abstract base class for all domain failures
abstract class Failure {
  final String message;
  const Failure(this.message);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Failure && other.message == message;
  }

  @override
  int get hashCode => message.hashCode;
}

/// Failure when server/network operation fails
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

/// Failure when cache/local storage operation fails
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Failure when validation fails
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Failure when authentication fails
class AuthenticationFailure extends Failure {
  const AuthenticationFailure(super.message);
}

/// Failure when authorization fails
class AuthorizationFailure extends Failure {
  const AuthorizationFailure(super.message);
}

/// Failure when network is not available
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Generic failure for unexpected errors
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}