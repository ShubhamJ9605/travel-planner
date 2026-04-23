/// Base class for all application-specific exceptions.
/// Use the typed subclasses throughout the data layer and handle
/// them in the presentation layer via the [Failure] hierarchy.
sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

/// Firebase Auth related failures (wrong password, user not found, etc.).
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Firestore / network data access failures.
class DataException extends AppException {
  const DataException(super.message);
}

/// Firebase Storage failures.
class StorageException extends AppException {
  const StorageException(super.message);
}

/// Network connectivity failure.
class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection.']);
}

/// Generic / unexpected failure.
class UnknownException extends AppException {
  const UnknownException([super.message = 'An unexpected error occurred.']);
}

// ── Either-style Failure for Domain layer ────────────────────────────────────

/// Typed failure result used in UseCases via [Either<Failure, T>].
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class DataFailure extends Failure {
  const DataFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
