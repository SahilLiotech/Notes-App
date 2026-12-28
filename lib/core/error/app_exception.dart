sealed class AppException implements Exception {
  final String message;
  final Object? cause;

  const AppException(this.message, {this.cause});

  @override
  String toString() => message;
}

final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}

final class AiServiceException extends AppException {
  const AiServiceException(super.message, {super.cause});
}

final class ExportException extends AppException {
  const ExportException(super.message, {super.cause});
}
