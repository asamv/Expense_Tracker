import 'dart:async';
import 'package:expense_tracker_v2/models/user.dart';
import 'package:expense_tracker_v2/services/email_service.dart';
import 'package:expense_tracker_v2/services/notification_service.dart';
import 'package:expense_tracker_v2/services/transfer_service.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker_v2/models/transaction.dart';
import 'package:expense_tracker_v2/models/category.dart';
import 'package:expense_tracker_v2/services/transaction_service.dart';
import 'package:expense_tracker_v2/services/database_service.dart';
import 'package:expense_tracker_v2/models/notification.dart' as app_notification;

class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();
  final NotificationService _notificationService = NotificationService();
  final EmailService _emailService = EmailService();
  final DatabaseService _dbService = DatabaseService();
  final TransferService _transferService = TransferService();

  User? _user;
  StreamSubscription<List<Transaction>>? _transactionSubscription;
  List<Transaction> _transactions = [];
  bool _limitWarningSentThisMonth = false;
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  Map<String, double> get monthlySummary {
    double income = 0;
    double expense = 0;
    for (var tx in _transactions) {
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expense += tx.amount;
      }
    }
    return {'income': income, 'expense': expense, 'balance': income - expense};
  }
  bool get isLoading => _isLoading;
  String? get error => _error;

  void updateUser(User? user) {
    if (user != null && _user?.id != user.id) {
      _user = user;
      loadMonthTransactions(user, DateTime.now());
    } else if (user == null) {
      _user = null;
      _transactionSubscription?.cancel();
      _transactions = [];
      notifyListeners();
    }
  }

  void loadMonthTransactions(User user, DateTime month) {
    _isLoading = true;
    notifyListeners();
    _transactionSubscription?.cancel();
    _limitWarningSentThisMonth = false;
    _transactionSubscription = _transactionService.watchMonthTransactions(user.id, month).listen((transactions) {
      _transactions = transactions;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<bool> addTransaction({
    required User user,
    required String description,
    required double amount,
    required TransactionCategory category,
    required bool isIncome,
    String? notes,
    String? recipientId,
  }) async {
    _error = null; // Clear previous errors
    if (!isIncome) {
      final currentBalance = monthlySummary['balance'] ?? 0.0;
      if (amount > currentBalance) {
        _error = "Insufficient Balance! Cannot add transaction.";
        notifyListeners();
        return false; // Stop the transaction
      }
    }

    final previousTotalExpenses = monthlySummary['expense'] ?? 0.0;
    await _transactionService.addTransaction(
      userId: user.id,
      description: description,
      amount: amount,
      category: category,
      isIncome: isIncome,
      notes: notes,
      recipientId: recipientId,
    );
    if (!isIncome) {
      _checkSpendingLimit(user, previousTotalExpenses + amount, previousTotalExpenses, category);
    }
    return true;
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _transactionService.updateTransaction(transaction);
  }

  Future<void> deleteTransaction(String transactionId) async {
    _transactions.removeWhere((tx) => tx.id == transactionId);
    notifyListeners();
    await _transactionService.deleteTransaction(transactionId);
  }

  Future<bool> sendMoney({
    required User sender,
    required String receiverId,
    required double amount,
    required TransactionCategory senderCategory,
  }) async {
    // Use the existing addTransaction logic which now includes the balance check
    final success = await addTransaction(
      user: sender,
      description: "Sent to ${await _dbService.getUser(receiverId).then((u) => u?.displayName ?? 'user')}",
      amount: amount,
      category: senderCategory,
      isIncome: false,
      recipientId: receiverId,
    );

    if (success) {
      await _transferService.createPendingTransfer(
          senderId: sender.id,
          receiverId: receiverId,
          amount: amount,
          senderName: sender.displayName ?? 'User',
          senderPhotoUrl: sender.photoUrl);
    }
    return success;
  }

  void _checkSpendingLimit(User user, double totalExpenses, double previousTotal, TransactionCategory category) {
    final limit = user.spendingLimit;
    if (limit <= 0 || _limitWarningSentThisMonth) return;

    final threshold = limit * 0.9;
    if (totalExpenses >= threshold && previousTotal < threshold) {
      final warningBody = 'You have reached 90% of your \$${limit.toStringAsFixed(2)} monthly limit.';
      _notificationService.createNotification(
        userId: user.id,
        type: app_notification.NotificationType.limitWarning,
        title: 'Spending Limit Warning',
        body: warningBody,
      );
      _emailService.sendSpendingLimitWarning(
        toEmail: user.email,
        toName: user.displayName ?? 'User',
        limit: limit,
        spent: totalExpenses,
        category: category.displayName,
        dashboardLink: '#',
      );
      _limitWarningSentThisMonth = true;
    }
  }
}
