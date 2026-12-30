import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/models/expense_model.dart';
import 'package:personal_expense_tracker/services/expense_service.dart';
import 'package:personal_expense_tracker/utils/currency_formatter.dart';

void main() {
  group('ExpenseCategory', () {
    test(
      'resolves known labels case-insensitively and falls back to other',
      () {
        expect(ExpenseCategory.fromLabel('Food'), ExpenseCategory.food);
        expect(ExpenseCategory.fromLabel('travel'), ExpenseCategory.travel);
        expect(ExpenseCategory.fromLabel('BILLS'), ExpenseCategory.bills);
        expect(ExpenseCategory.fromLabel('Shopping'), ExpenseCategory.shopping);
        expect(ExpenseCategory.fromLabel('Unknown'), ExpenseCategory.other);
        expect(ExpenseCategory.fromLabel(null), ExpenseCategory.other);
      },
    );
  });

  group('ExpenseModel', () {
    test('fromMap decodes Firestore Timestamp fields accurately', () {
      final date = DateTime(2026, 12, 30);
      final createdAt = DateTime(2026, 12, 30, 10, 30);
      final expense = ExpenseModel.fromMap(<String, dynamic>{
        'title': ' Metro Pass ',
        'amount': 450,
        'category': 'Travel',
        'date': Timestamp.fromDate(date),
        'notes': ' Monthly card recharge ',
        'userId': 'uid_123',
        'createdAt': Timestamp.fromDate(createdAt),
      }, id: 'exp_1');

      expect(expense.id, 'exp_1');
      expect(expense.title, 'Metro Pass');
      expect(expense.amount, 450.0);
      expect(expense.category, ExpenseCategory.travel);
      expect(expense.date, date);
      expect(expense.notes, 'Monthly card recharge');
      expect(expense.userId, 'uid_123');
      expect(expense.createdAt, createdAt);
    });

    test('toFirestoreCreate emits keys matching firestore.rules schema', () {
      final expense = ExpenseModel(
        id: 'exp_2',
        title: 'Lunch',
        amount: 220.5,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 30),
        notes: 'Office canteen',
        userId: 'uid_abc',
        createdAt: DateTime(2026, 12, 30, 13),
      );

      final payload = expense.toFirestoreCreate();
      expect(
        payload.keys.toSet(),
        equals({
          'title',
          'amount',
          'category',
          'date',
          'notes',
          'userId',
          'createdAt',
        }),
      );
      expect(payload['category'], 'Food');
      expect(payload['userId'], 'uid_abc');
      expect(payload['date'], isA<Timestamp>());
      expect(payload['createdAt'], isA<FieldValue>());
    });
  });

  group('ExpenseService.sortMostRecentFirst', () {
    test('orders by date descending then createdAt descending', () {
      final olderDay = ExpenseModel(
        id: '1',
        title: 'Old',
        amount: 100,
        category: ExpenseCategory.other,
        date: DateTime(2026, 12, 28),
        notes: '',
        userId: 'u',
        createdAt: DateTime(2026, 12, 28, 20),
      );
      final sameDayEarlier = ExpenseModel(
        id: '2',
        title: 'Morning Coffee',
        amount: 150,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 30),
        notes: '',
        userId: 'u',
        createdAt: DateTime(2026, 12, 30, 9),
      );
      final sameDayLater = ExpenseModel(
        id: '3',
        title: 'Dinner',
        amount: 600,
        category: ExpenseCategory.food,
        date: DateTime(2026, 12, 30),
        notes: '',
        userId: 'u',
        createdAt: DateTime(2026, 12, 30, 21),
      );

      final sorted = ExpenseService.sortMostRecentFirst([
        olderDay,
        sameDayEarlier,
        sameDayLater,
      ]);

      expect(sorted.map((e) => e.id).toList(), ['3', '2', '1']);
    });
  });

  group('AppFormatters', () {
    test('formats INR currency and friendly dates', () {
      expect(AppFormatters.currency(1250.5), '₹1,250.50');
      final now = DateTime(2026, 12, 30);
      expect(
        AppFormatters.friendlyDate(DateTime(2026, 12, 30), now: now),
        'Today, 30 Dec',
      );
      expect(
        AppFormatters.friendlyDate(DateTime(2026, 12, 29), now: now),
        'Yesterday, 29 Dec',
      );
      expect(
        AppFormatters.friendlyDate(DateTime(2026, 12, 20), now: now),
        '20 Dec 2026',
      );
    });
  });
}
