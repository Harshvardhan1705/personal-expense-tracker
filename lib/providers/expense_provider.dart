import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';

/// Holds real-time expense data scoped to the currently authenticated user.
class ExpenseProvider extends ChangeNotifier {
  ExpenseProvider({required this._expenseService});

  final ExpenseService _expenseService;

  StreamSubscription<List<ExpenseModel>>? _subscription;
  String? _activeUserId;

  List<ExpenseModel> _expenses = const <ExpenseModel>[];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _actionErrorMessage;

  List<ExpenseModel> get expenses => _expenses;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get actionErrorMessage => _actionErrorMessage;
  String? get activeUserId => _activeUserId;

  double get totalSpent =>
      _expenses.fold<double>(0, (sum, item) => sum + item.amount);

  int get expenseCount => _expenses.length;

  /// Binds this provider's real-time stream to [uid], or clears state when
  /// [uid] is null (signed out).
  void bindToUser(String? uid) {
    if (_activeUserId == uid) return;

    _subscription?.cancel();
    _subscription = null;
    _activeUserId = uid;
    _errorMessage = null;
    _actionErrorMessage = null;

    if (uid == null) {
      _expenses = const <ExpenseModel>[];
      _isLoading = false;
      notifyListeners();
      return;
    }

    _subscribe(uid);
  }

  /// Retries the Firestore expense stream for the active user.
  void retry() {
    final uid = _activeUserId;
    if (uid == null) return;
    _subscription?.cancel();
    _subscribe(uid);
  }

  void _subscribe(String uid) {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _subscription = _expenseService
        .watchExpenses(uid)
        .listen(
          (items) {
            _expenses = items;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (Object error) {
            _isLoading = false;
            _errorMessage = error is ExpenseServiceException
                ? error.message
                : 'Failed to load expenses. Please try again.';
            notifyListeners();
          },
        );
  }

  /// Persists a new expense for the currently authenticated user.
  /// Guards against duplicate submissions while a save is already in progress.
  Future<bool> addExpense({
    required String title,
    required double amount,
    required ExpenseCategory category,
    required DateTime date,
    required String notes,
  }) async {
    final uid = _activeUserId;
    if (uid == null) {
      _actionErrorMessage = 'You must be signed in to add an expense.';
      notifyListeners();
      return false;
    }
    if (_isSaving) return false;

    _isSaving = true;
    _actionErrorMessage = null;
    notifyListeners();

    try {
      await _expenseService.addExpense(
        uid: uid,
        title: title,
        amount: amount,
        category: category,
        date: date,
        notes: notes,
      );
      return true;
    } on ExpenseServiceException catch (e) {
      _actionErrorMessage = e.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Deletes an existing expense belonging to the currently signed-in user.
  Future<bool> deleteExpense(String expenseId) async {
    final uid = _activeUserId;
    if (uid == null) {
      _actionErrorMessage = 'You must be signed in to delete an expense.';
      notifyListeners();
      return false;
    }

    _actionErrorMessage = null;
    try {
      await _expenseService.deleteExpense(uid: uid, expenseId: expenseId);
      return true;
    } on ExpenseServiceException catch (e) {
      _actionErrorMessage = e.message;
      notifyListeners();
      return false;
    }
  }

  void clearActionError() {
    if (_actionErrorMessage != null) {
      _actionErrorMessage = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
