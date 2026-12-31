import 'package:flutter_test/flutter_test.dart';
import 'package:lexiva/core/app_error.dart';
import 'package:lexiva/services/auth_service.dart';

void main() {
  group('AppError.from', () {
    test('maps AuthException accurately', () {
      const authError = AuthException('wrong-password', 'Incorrect password.');
      final result = AppError.from(authError);
      expect(result.category, ErrorCategory.auth);
      expect(result.code, 'wrong-password');
      expect(result.message, 'Incorrect password.');
      expect(result.canRetry, isTrue);
    });

    test('maps email-already-in-use as non-retryable', () {
      const authError = AuthException(
        'email-already-in-use',
        'Account already exists.',
      );
      final result = AppError.from(authError);
      expect(result.canRetry, isFalse);
    });

    test('maps FormatException to validation error', () {
      const formatError = FormatException('Invalid file size.');
      final result = AppError.from(formatError);
      expect(result.category, ErrorCategory.validation);
      expect(result.canRetry, isFalse);
    });

    test('maps StateError to database error', () {
      final stateError = StateError('Record not found.');
      final result = AppError.from(stateError);
      expect(result.category, ErrorCategory.database);
      expect(result.canRetry, isTrue);
    });

    test('maps network exception text to network error', () {
      final result = AppError.from(Exception('SocketException: timeout'));
      expect(result.category, ErrorCategory.network);
      expect(result.canRetry, isTrue);
    });
  });
}
