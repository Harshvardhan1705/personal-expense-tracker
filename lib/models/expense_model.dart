import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

/// Supported expense categories matching the assessment and Firestore rules.
enum ExpenseCategory {
  food('Food', Icons.restaurant_rounded, Color(0xFFD97706), Color(0xFFFEF3C7)),
  travel(
    'Travel',
    Icons.directions_transit_rounded,
    Color(0xFF2563EB),
    Color(0xFFDBEAFE),
  ),
  bills(
    'Bills',
    Icons.receipt_long_rounded,
    Color(0xFF7C3AED),
    Color(0xFFEDE9FE),
  ),
  shopping(
    'Shopping',
    Icons.shopping_bag_rounded,
    Color(0xFFDB2777),
    Color(0xFFFCE7F3),
  ),
  other('Other', Icons.category_rounded, Color(0xFF475569), Color(0xFFE2E8F0));

  const ExpenseCategory(
    this.label,
    this.icon,
    this.color,
    this.backgroundColor,
  );

  /// Exact string value persisted to Cloud Firestore.
  final String label;
  final IconData icon;
  final Color color;
  final Color backgroundColor;

  /// Resolves a stored category string to its enum value, defaulting to [other].
  static ExpenseCategory fromLabel(String? value) {
    if (value == null) return ExpenseCategory.other;
    for (final category in ExpenseCategory.values) {
      if (category.label.toLowerCase() == value.trim().toLowerCase()) {
        return category;
      }
    }
    return ExpenseCategory.other;
  }
}

/// Immutable representation of a user expense stored at
/// `users/{uid}/expenses/{expenseId}`.
class ExpenseModel {
  const ExpenseModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.notes,
    required this.userId,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String notes;
  final String userId;
  final DateTime createdAt;
  final DateTime? updatedAt;

  /// Creates an [ExpenseModel] from a Firestore document snapshot.
  factory ExpenseModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return ExpenseModel.fromMap(data, id: doc.id);
  }

  /// Creates an [ExpenseModel] from a raw map (useful for tests & decoding).
  factory ExpenseModel.fromMap(Map<String, dynamic> map, {required String id}) {
    final rawAmount = map['amount'];
    final parsedAmount = rawAmount is num ? rawAmount.toDouble() : 0.0;

    return ExpenseModel(
      id: id,
      title: (map['title'] as String?)?.trim() ?? '',
      amount: parsedAmount,
      category: ExpenseCategory.fromLabel(map['category'] as String?),
      date: _readDateTime(map['date']) ?? DateTime.now(),
      notes: (map['notes'] as String?)?.trim() ?? '',
      userId: (map['userId'] as String?) ?? '',
      createdAt: _readDateTime(map['createdAt']) ?? DateTime.now(),
      updatedAt: _readDateTime(map['updatedAt']),
    );
  }

  /// Serializes this expense for initial creation in Cloud Firestore.
  /// Uses [FieldValue.serverTimestamp] for `createdAt` to satisfy security rules.
  Map<String, dynamic> toFirestoreCreate() {
    return <String, dynamic>{
      'title': title.trim(),
      'amount': amount,
      'category': category.label,
      'date': Timestamp.fromDate(date),
      'notes': notes.trim(),
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  /// Serializes editable fields for updating an existing expense document.
  /// Keeps `userId` and `createdAt` unchanged for Firestore rule immutability.
  Map<String, dynamic> toFirestoreUpdate() {
    return <String, dynamic>{
      'title': title.trim(),
      'amount': amount,
      'category': category.label,
      'date': Timestamp.fromDate(date),
      'notes': notes.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  ExpenseModel copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? notes,
    String? userId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ExpenseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      notes: notes ?? this.notes,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static DateTime? _readDateTime(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExpenseModel &&
        other.id == id &&
        other.title == title &&
        other.amount == amount &&
        other.category == category &&
        other.date == date &&
        other.notes == notes &&
        other.userId == userId;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, amount, category, date, notes, userId);
}
