import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/expense_model.dart';
import 'firebase_service.dart';

/// User-facing exception thrown by [ExpenseService].
class ExpenseServiceException implements Exception {
  const ExpenseServiceException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Manages real-time Cloud Firestore CRUD operations under
/// `users/{uid}/expenses/{expenseId}`.
class ExpenseService {
  ExpenseService({FirebaseFirestore? firestore})
    : _firestoreOverride = firestore;

  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseService.instance.firestore;

  CollectionReference<Map<String, dynamic>> _collection(String uid) {
    return _firestore.collection('users').doc(uid).collection('expenses');
  }

  /// Streams only the given user's expenses ordered most recent first.
  ///
  /// Uses a single-field `orderBy('date', descending: true)` query (no
  /// composite index required) and applies a deterministic secondary sort by
  /// `createdAt` descending on the client.
  Stream<List<ExpenseModel>> watchExpenses(String uid) {
    return _collection(uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map(ExpenseModel.fromFirestore)
              .toList(growable: false);
          return sortMostRecentFirst(items);
        })
        .handleError((Object error) {
          throw _wrapError(error, fallback: 'Failed to load expenses.');
        });
  }

  /// Adds a new expense document scoped to [uid].
  Future<String> addExpense({
    required String uid,
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    required String notes,
  }) async {
    try {
      final docRef = _collection(uid).doc();
      final expense = ExpenseModel(
        id: docRef.id,
        title: title.trim(),
        amount: amount,
        category: category,
        date: date,
        notes: notes.trim(),
        userId: uid,
        createdAt: DateTime.now(),
      );
      await docRef.set(expense.toFirestoreCreate());
      return docRef.id;
    } catch (error) {
      throw _wrapError(error, fallback: 'Could not save expense.');
    }
  }

  /// Deletes an expense document belonging to [uid].
  Future<void> deleteExpense({
    required String uid,
    required String expenseId,
  }) async {
    try {
      await _collection(uid).doc(expenseId).delete();
    } catch (error) {
      throw _wrapError(error, fallback: 'Could not delete expense.');
    }
  }

  /// Sorts expenses by expense date descending, then creation time descending.
  static List<ExpenseModel> sortMostRecentFirst(List<ExpenseModel> items) {
    final sorted = List<ExpenseModel>.from(items);
    sorted.sort((a, b) {
      final dateCmp = b.date.compareTo(a.date);
      if (dateCmp != 0) return dateCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return sorted;
  }

  static ExpenseServiceException _wrapError(
    Object error, {
    required String fallback,
  }) {
    if (error is ExpenseServiceException) return error;
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return const ExpenseServiceException(
            'Access denied. Check your Firestore security rules and sign-in state.',
            code: 'permission-denied',
          );
        case 'unavailable':
          return const ExpenseServiceException(
            'Cloud Firestore is temporarily unavailable. Check your internet connection.',
            code: 'unavailable',
          );
        case 'deadline-exceeded':
          return const ExpenseServiceException(
            'The request timed out. Please try again.',
            code: 'deadline-exceeded',
          );
        case 'not-found':
          return const ExpenseServiceException(
            'This expense could not be found.',
            code: 'not-found',
          );
        default:
          return ExpenseServiceException(
            error.message ?? fallback,
            code: error.code,
          );
      }
    }
    return ExpenseServiceException(fallback);
  }
}
