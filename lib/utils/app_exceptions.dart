/// Custom exception class for better error handling throughout the app
class AppException implements Exception {
  final String message;
  final String code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  const AppException({
    required this.message,
    required this.code,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() {
    return 'AppException: $code - $message${originalError != null ? ' (Original: $originalError)' : ''}';
  }

  // Factory constructors for common error types
  factory AppException.network(String message, {dynamic originalError}) {
    return AppException(
      message: message,
      code: 'NETWORK_ERROR',
      originalError: originalError,
    );
  }

  factory AppException.auth(String message, {dynamic originalError}) {
    return AppException(
      message: message,
      code: 'AUTH_ERROR',
      originalError: originalError,
    );
  }

  factory AppException.firestore(String message, {dynamic originalError}) {
    return AppException(
      message: message,
      code: 'FIRESTORE_ERROR',
      originalError: originalError,
    );
  }

  factory AppException.validation(String message, {dynamic originalError}) {
    return AppException(
      message: message,
      code: 'VALIDATION_ERROR',
      originalError: originalError,
    );
  }

  factory AppException.unknown(String message, {dynamic originalError}) {
    return AppException(
      message: message,
      code: 'UNKNOWN_ERROR',
      originalError: originalError,
    );
  }

  // Helper method to get user-friendly error messages
  String get userFriendlyMessage {
    switch (code) {
      case 'NETWORK_ERROR':
        return 'Network connection error. Please check your internet connection and try again.';
      case 'AUTH_ERROR':
        return 'Authentication failed. Please check your credentials and try again.';
      case 'FIRESTORE_ERROR':
        return 'Database error. Please try again later.';
      case 'VALIDATION_ERROR':
        return message; // Validation messages are usually user-friendly
      case 'UNKNOWN_ERROR':
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}
