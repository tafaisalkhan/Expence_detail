// Firebase temporarily disabled
// import 'package:cloud_firestore/cloud_firestore.dart';

enum ExpenseType {
  fee,
  grocery,
  transport,
  utilities,
  entertainment,
  healthcare,
  education,
  other
}

class Expense {
  final String? id;
  final String userId;
  final ExpenseType type;
  final double actualExpense;
  final double extraPay;
  final String? notes; // Optional field for additional items
  final DateTime date;
  final DateTime createdAt;

  Expense({
    this.id,
    required this.userId,
    required this.type,
    required this.actualExpense,
    this.extraPay = 0.0,
    this.notes,
    required this.date,
    required this.createdAt,
  });

  double get totalExpense => actualExpense + extraPay;

  String get typeString => type.toString().split('.').last;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': typeString,
      'actualExpense': actualExpense,
      'extraPay': extraPay,
      'notes': notes,
      'date': date.millisecondsSinceEpoch, // Using timestamp instead of Firestore Timestamp
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map, String id) {
    return Expense(
      id: id,
      userId: map['userId'] ?? '',
      type: ExpenseType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => ExpenseType.other,
      ),
      actualExpense: (map['actualExpense'] ?? 0.0).toDouble(),
      extraPay: (map['extraPay'] ?? 0.0).toDouble(),
      notes: map['notes'],
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] ?? DateTime.now().millisecondsSinceEpoch),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch),
    );
  }

  Expense copyWith({
    String? id,
    String? userId,
    ExpenseType? type,
    double? actualExpense,
    double? extraPay,
    String? notes,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      actualExpense: actualExpense ?? this.actualExpense,
      extraPay: extraPay ?? this.extraPay,
      notes: notes ?? this.notes,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
