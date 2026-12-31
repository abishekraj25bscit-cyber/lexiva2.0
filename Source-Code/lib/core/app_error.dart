import '../services/auth_service.dart';

enum ErrorCategory { auth, database, network, validation, unknown }

/// Centralized application error model with user-friendly messages.
class AppError implements Exception {
  const AppError({
    required this.category,
    required this.message,
    this.code,
    this.canRetry = true,
  });

  final ErrorCategory category;
  final String message;
  final String? code;
  final bool canRetry;

  factory AppError.from(Object error) {
    if (error is AppError) return error;

    if (error is AuthException) {
      return AppError(
        category: ErrorCategory.auth,
        code: error.code,
        message: error.message,
        canRetry: error.code != 'email-already-in-use',
      );
    }

    if (error is FormatException) {
      return AppError(
        category: ErrorCategory.validation,
        message: error.message,
        canRetry: false,
      );
    }

    if (error is StateError) {
      return AppError(
        category: ErrorCategory.database,
        message: error.message,
        canRetry: true,
      );
    }

    final text = error.toString().toLowerCase();
    if (text.contains('socket') ||
        text.contains('network') ||
        text.contains('timeout') ||
        text.contains('connection')) {
      return const AppError(
        category: ErrorCategory.network,
        message: 'Unable to reach the server. Check your connection and retry.',
        canRetry: true,
      );
    }

    return const AppError(
      category: ErrorCategory.unknown,
      message: 'Something went wrong. Please try again.',
      canRetry: true,
    );
  }

  @override
  String toString() => message;
}
