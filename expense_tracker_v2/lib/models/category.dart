enum TransactionCategory {
  food,
  transport,
  entertainment,
  utilities,
  health,
  shopping,
  salary,
  investment,
  other,
}

extension CategoryExtension on TransactionCategory {
  String get displayName {
    switch (this) {
      case TransactionCategory.food:
        return 'Food';
      case TransactionCategory.transport:
        return 'Transport';
      case TransactionCategory.entertainment:
        return 'Entertainment';
      case TransactionCategory.utilities:
        return 'Utilities';
      case TransactionCategory.health:
        return 'Health';
      case TransactionCategory.shopping:
        return 'Shopping';
      case TransactionCategory.salary:
        return 'Salary';
      case TransactionCategory.investment:
        return 'Investment';
      case TransactionCategory.other:
        return 'Other';
    }
  }

  int get iconCode {
    switch (this) {
      case TransactionCategory.food:
        return 0xe56f;
      case TransactionCategory.transport:
        return 0xf0573;
      case TransactionCategory.entertainment:
        return 0xe214;
      case TransactionCategory.utilities:
        return 0xf0e7f;
      case TransactionCategory.health:
        return 0xf02dd;
      case TransactionCategory.shopping:
        return 0xf1cc;
      case TransactionCategory.salary:
        return 0xe227;
      case TransactionCategory.investment:
        return 0xf053e;
      case TransactionCategory.other:
        return 0xe5cd;
    }
  }

  bool get isIncome {
    return this == TransactionCategory.salary || this == TransactionCategory.investment;
  }
}
