import 'package:flutter_test/flutter_test.dart';
import '../lib/utils/validation_service.dart';
import '../lib/utils/app_exceptions.dart';

void main() {
  group('ValidationService Tests', () {
    test('valid email should pass validation', () {
      final result = ValidationService.validateEmail('test@example.com');
      expect(result, null);
    });

    test('invalid email should return error', () {
      final result = ValidationService.validateEmail('invalid-email');
      expect(result, isNotNull);
      expect(result, contains('valid email'));
    });

    test('null email should return error', () {
      final result = ValidationService.validateEmail(null);
      expect(result, isNotNull);
      expect(result, contains('required'));
    });

    test('strong password should pass validation', () {
      final result = ValidationService.validatePassword('StrongPass123!');
      expect(result, null);
    });

    test('weak password should return error', () {
      final result = ValidationService.validatePassword('weak');
      expect(result, isNotNull);
      expect(result, contains('at least 8 characters'));
    });

    test('matching passwords should pass validation', () {
      final result = ValidationService.validateConfirmPassword('password123', 'password123');
      expect(result, null);
    });

    test('non-matching passwords should return error', () {
      final result = ValidationService.validateConfirmPassword('password123', 'different');
      expect(result, isNotNull);
      expect(result, contains('do not match'));
    });
  });

  group('AppException Tests', () {
    test('AppException should contain correct information', () {
      final exception = AppException.auth('Login failed', originalError: 'Firebase error');

      expect(exception.message, 'Login failed');
      expect(exception.code, 'AUTH_ERROR');
      expect(exception.originalError, 'Firebase error');
    });

    test('userFriendlyMessage should return appropriate message', () {
      final authException = AppException.auth('Login failed');
      final networkException = AppException.network('Connection failed');

      expect(authException.userFriendlyMessage, contains('Authentication failed'));
      expect(networkException.userFriendlyMessage, contains('Network connection'));
    });
  });

  group('Form Validation Tests', () {
    test('valid sign up form should pass', () {
      final result = ValidationService.validateSignUpForm(
        email: 'test@example.com',
        password: 'StrongPass123!',
        confirmPassword: 'StrongPass123!',
        firstName: 'John',
        lastName: 'Doe',
      );

      expect(ValidationService.isFormValid(result), true);
      expect(result.values.every((error) => error == null), true);
    });

    test('invalid sign up form should return errors', () {
      final result = ValidationService.validateSignUpForm(
        email: 'invalid-email',
        password: 'weak',
        confirmPassword: 'different',
        firstName: '',
        lastName: 'Doe',
      );

      expect(ValidationService.isFormValid(result), false);
      expect(result['email'], isNotNull);
      expect(result['password'], isNotNull);
      expect(result['confirmPassword'], isNotNull);
      expect(result['firstName'], isNotNull);
    });
  });
}
