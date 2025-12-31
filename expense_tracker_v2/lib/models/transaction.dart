import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker_v2/models/category.dart';

class Transaction {
  final String id;
  final String userId;
  final String description;
  final double amount;
  final TransactionCategory category;
  final DateTime date;
  final bool isIncome;
  final String? notes;
  final String? recipientId; // New field

  Transaction({
    required this.id,
    required this.userId,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.isIncome,
    this.notes,
    this.recipientId, // Add to constructor
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'description': description,
      'amount': amount,
      'category': category.name,
      'date': Timestamp.fromDate(date),
      'isIncome': isIncome,
      'notes': notes,
      'recipientId': recipientId, // Add to map
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      description: map['description'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: TransactionCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => TransactionCategory.other,
      ),
      date: (map['date'] as Timestamp).toDate(),
      isIncome: map['isIncome'] ?? false,
      notes: map['notes'],
      recipientId: map['recipientId'], // Read from map
    );
  }

  Transaction copyWith({
    String? id,
    String? userId,
    String? description,
    double? amount,
    TransactionCategory? category,
    DateTime? date,
    bool? isIncome,
    String? notes,
    String? recipientId,
  }) {
    return Transaction(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      isIncome: isIncome ?? this.isIncome,
      notes: notes ?? this.notes,
      recipientId: recipientId ?? this.recipientId,
    );
  }
}
