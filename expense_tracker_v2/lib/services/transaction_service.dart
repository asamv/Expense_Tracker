import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:expense_tracker_v2/models/category.dart';
import 'package:expense_tracker_v2/models/transaction.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'transactions';

  Future<void> addTransaction({
    required String userId,
    required String description,
    required double amount,
    required TransactionCategory category,
    required bool isIncome,
    String? notes,
    String? recipientId,
  }) async {
    final id = _firestore.collection(_collectionName).doc().id;
    final transaction = Transaction(
      id: id,
      userId: userId,
      description: description,
      amount: amount,
      category: category,
      date: DateTime.now(),
      isIncome: isIncome,
      notes: notes,
      recipientId: recipientId,
    );
    await _firestore.collection(_collectionName).doc(id).set(transaction.toMap());
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _firestore.collection(_collectionName).doc(transaction.id).update(transaction.toMap());
  }

  Future<void> deleteTransaction(String transactionId) async {
    await _firestore.collection(_collectionName).doc(transactionId).delete();
  }

  Stream<List<Transaction>> watchMonthTransactions(String userId, DateTime month) {
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0).add(const Duration(days: 1));

    return _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThan: end)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Transaction.fromMap(doc.data())).toList());
  }

  Future<List<Transaction>> getTransactionsInDateRange(String userId, DateTime start, DateTime end) async {
    final querySnapshot = await _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .orderBy('date', descending: true)
        .get();

    return querySnapshot.docs.map((doc) => Transaction.fromMap(doc.data())).toList();
  }

  // New method to get the balance before a certain date.
  // This query requires a composite index in Firestore.
  Future<double> getBalanceBeforeDate(String userId, DateTime date) async {
    final querySnapshot = await _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .where('date', isLessThan: date)
        .get();

    double balance = 0.0;
    for (var doc in querySnapshot.docs) {
      final tx = Transaction.fromMap(doc.data());
      if (tx.isIncome) {
        balance += tx.amount;
      } else {
        balance -= tx.amount;
      }
    }
    return balance;
  }
}
