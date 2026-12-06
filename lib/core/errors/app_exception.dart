/// Base exception type for domain and data layer errors.
sealed class AppException implements Exception {
  final String message;
  final Object? cause;

  const AppException(this.message, {this.cause});

  @override
  String toString() => message;
}

/// Exception thrown when remote MockAPI communication fails.
final class NetworkException extends AppException {
  final int? statusCode;

  const NetworkException(
    super.message, {
    this.statusCode,
    super.cause,
  });
}

/// Exception thrown when local persistence read/write fails.
final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}
