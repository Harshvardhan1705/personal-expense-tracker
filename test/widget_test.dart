import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_expense_tracker/main.dart';
import 'package:personal_expense_tracker/models/expense_model.dart';
import 'package:personal_expense_tracker/theme/app_theme.dart';
import 'package:personal_expense_tracker/widgets/expense_card.dart';
import 'package:personal_expense_tracker/widgets/summary_card.dart';

void main() {
  testWidgets('Shows FirebaseSetupScreen when Firebase is not configured', (
    tester,
  ) async {
    await tester.pumpWidget(
      const PersonalExpenseTrackerApp(
        firebaseReady: false,
        firebaseError: 'Run flutterfire configure first.',
      ),
    );

    expect(find.text('Firebase Setup Required'), findsOneWidget);
    expect(find.text('Run flutterfire configure first.'), findsOneWidget);
    expect(find.text('Steps to connect Firebase'), findsOneWidget);
  });

  testWidgets('SummaryCard displays total spent and expense count', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(
          body: SummaryCard(
            totalSpent: 2450.75,
            expenseCount: 3,
            latestCategoryLabel: 'Food',
          ),
        ),
      ),
    );

    expect(find.text('Total Spent'), findsOneWidget);
    expect(find.text('₹2,450.75'), findsOneWidget);
    expect(find.text('3 expenses'), findsOneWidget);
    expect(
      find.text('Latest entry in Food • Synced with Firestore'),
      findsOneWidget,
    );
  });

  testWidgets('ExpenseCard renders expense details and delete action', (
    tester,
  ) async {
    var deleted = false;
    final expense = ExpenseModel(
      id: 'exp_1',
      title: 'Team Lunch',
      amount: 850,
      category: ExpenseCategory.food,
      date: DateTime.now(),
      notes: 'Paid with card',
      userId: 'uid_1',
      createdAt: DateTime.now(),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: ExpenseCard(expense: expense, onDelete: () => deleted = true),
        ),
      ),
    );

    expect(find.text('Team Lunch'), findsOneWidget);
    expect(find.text('₹850.00'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Paid with card'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete expense'));
    await tester.pump();
    expect(deleted, isTrue);
  });
}
