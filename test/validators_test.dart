import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/utils/validators.dart';

void main() {
  group('AppValidators.name', () {
    test('rejects empty and single-character names', () {
      expect(AppValidators.name(''), isNotNull);
      expect(AppValidators.name('   '), isNotNull);
      expect(AppValidators.name('A'), isNotNull);
    });

    test('accepts valid names', () {
      expect(AppValidators.name('Harshvardhan'), isNull);
      expect(AppValidators.name('Harsh Sharma'), isNull);
    });
  });

  group('AppValidators.email', () {
    test('rejects invalid emails', () {
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('invalid'), isNotNull);
      expect(AppValidators.email('a@b'), isNotNull);
    });

    test('accepts valid emails', () {
      expect(AppValidators.email('user@example.com'), isNull);
      expect(AppValidators.email(' harsh.dev+test@domain.co.in '), isNull);
    });
  });

  group('AppValidators.password', () {
    test('enforces minimum length of 6', () {
      expect(AppValidators.password(''), isNotNull);
      expect(AppValidators.password('12345'), isNotNull);
      expect(AppValidators.password('123456'), isNull);
    });

    test('confirmPassword checks equality', () {
      expect(AppValidators.confirmPassword('secret1', 'secret2'), isNotNull);
      expect(AppValidators.confirmPassword('secret1', 'secret1'), isNull);
    });
  });

  group('AppValidators.expense fields', () {
    test('expenseTitle validates required and max length', () {
      expect(AppValidators.expenseTitle(''), isNotNull);
      expect(AppValidators.expenseTitle('Lunch'), isNull);
      expect(AppValidators.expenseTitle('x' * 101), isNotNull);
    });

    test('amount validates strictly positive finite numbers', () {
      expect(AppValidators.amount(''), isNotNull);
      expect(AppValidators.amount('abc'), isNotNull);
      expect(AppValidators.amount('0'), isNotNull);
      expect(AppValidators.amount('-50'), isNotNull);
      expect(AppValidators.amount('100000001'), isNotNull);
      expect(AppValidators.amount('250.75'), isNull);
      expect(AppValidators.amount('1,200.50'), isNull);
      expect(AppValidators.parseAmount('1,200.50'), 1200.50);
    });

    test('notes allows empty string and enforces max length', () {
      expect(AppValidators.notes(''), isNull);
      expect(AppValidators.notes('Paid via UPI'), isNull);
      expect(AppValidators.notes('n' * 501), isNotNull);
    });
  });
}
