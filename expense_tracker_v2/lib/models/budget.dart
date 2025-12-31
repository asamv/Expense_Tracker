import 'package:expense_tracker_v2/models/category.dart';

class Budget {
  final String id;
  final String userId;
  final TransactionCategory category;
  final double limit;
  final DateTime month; // First day of the month
  final DateTime createdAt;

  Budget({
    required this.id,
    required this.userId,
    required this.category,
    required this.limit,
    required this.month,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'category': category.name,
      'limit': limit,
      'month': month.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as String,
      userId: map['userId'] as String,
      category: TransactionCategory.values.firstWhere(
        (e) => e.name == map['category'],
        orElse: () => TransactionCategory.other,
      ),
      limit: (map['limit'] as num).toDouble(),
      month: DateTime.parse(map['month'] as String),
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Budget copyWith({
    String? id,
    String? userId,
    TransactionCategory? category,
    double? limit,
    DateTime? month,
    DateTime? createdAt,
  }) {
    return Budget(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      category: category ?? this.category,
      limit: limit ?? this.limit,
      month: month ?? this.month,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
