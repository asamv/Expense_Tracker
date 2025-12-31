import 'package:collection/collection.dart';
import 'package:expense_tracker_v2/models/category.dart';
import 'package:expense_tracker_v2/models/transaction.dart';
import 'package:expense_tracker_v2/services/transaction_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChartDataPoint {
  final String x;
  final double y;
  ChartDataPoint(this.x, this.y);
}

enum DateRange { lastWeek, lastMonth, lastYear }

class AnalyticsProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();

  List<Transaction> _transactions = [];
  DateRange _selectedRange = DateRange.lastMonth;
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  DateRange get selectedRange => _selectedRange;
  bool get isLoading => _isLoading;

  Future<void> fetchTransactions(String userId, DateRange range) async {
    _isLoading = true;
    _selectedRange = range;
    notifyListeners();

    DateTime now = DateTime.now();
    DateTime startDate;

    switch (range) {
      case DateRange.lastWeek:
        startDate = DateTime(now.year, now.month, now.day - 6);
        break;
      case DateRange.lastMonth:
        startDate = now.subtract(const Duration(days: 30));
        break;
      case DateRange.lastYear:
        startDate = DateTime(now.year - 1, now.month, now.day);
        break;
    }

    _transactions = await _transactionService.getTransactionsInDateRange(userId, startDate, now);
    _isLoading = false;
    notifyListeners();
  }

  List<ChartDataPoint> get expenseByCategoryChartData {
    final Map<String, double> categoryMap = {};
    for (var tx in _transactions.where((tx) => !tx.isIncome)) {
      categoryMap.update(tx.category.displayName, (value) => value + tx.amount, ifAbsent: () => tx.amount);
    }
    return categoryMap.entries.map((e) => ChartDataPoint(e.key, e.value)).toList();
  }

  List<ChartDataPoint> get balanceChartData {
    if (_transactions.isEmpty) return [];

    final sortedTx = List<Transaction>.from(_transactions)..sort((a, b) => a.date.compareTo(b.date));

    var groupedTx = groupBy(sortedTx, (Transaction tx) {
      switch (_selectedRange) {
        case DateRange.lastWeek:
          return DateFormat('yyyy-MM-dd').format(tx.date);
        case DateRange.lastMonth:
          return 'Week ${(tx.date.day / 7).ceil()}';
        case DateRange.lastYear:
          return DateFormat('MMM yyyy').format(tx.date);
      }
    });
    
    final Map<String, double> dailyNetMap = {};
    DateTime now = DateTime.now();
    switch (_selectedRange) {
      case DateRange.lastWeek:
        for (int i = 6; i >= 0; i--) {
          dailyNetMap[DateFormat('yyyy-MM-dd').format(now.subtract(Duration(days: i)))] = 0;
        }
        break;
      case DateRange.lastMonth:
         dailyNetMap.addAll({'Week 1': 0, 'Week 2': 0, 'Week 3': 0, 'Week 4': 0, 'Week 5':0});
         break;
      case DateRange.lastYear:
         for (int i = 11; i >= 0; i--) {
          dailyNetMap[DateFormat('MMM yyyy').format(DateTime(now.year, now.month - i, 1))] = 0;
        }
        break;
    }

    groupedTx.forEach((key, transactions) {
      final total = transactions.fold<double>(0, (prev, tx) => prev + (tx.isIncome ? tx.amount : -tx.amount));
      dailyNetMap[key] = total;
    });

    double accumulatedBalance = 0;
    final sortedKeys = dailyNetMap.keys.toList()..sort((a,b) {
      if (_selectedRange == DateRange.lastWeek) return a.compareTo(b);
      if (_selectedRange == DateRange.lastYear) {
        return DateFormat('MMM yyyy').parse(a).compareTo(DateFormat('MMM yyyy').parse(b));
      }
      return a.compareTo(b);
    });
    
    return sortedKeys.map((key) {
      accumulatedBalance += dailyNetMap[key]!;
      final displayKey = _selectedRange == DateRange.lastWeek ? DateFormat('E').format(DateFormat('yyyy-MM-dd').parse(key)) : key;
      return ChartDataPoint(displayKey, accumulatedBalance);
    }).toList();
  }
}
