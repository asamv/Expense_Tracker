import 'package:expense_tracker_v2/models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:expense_tracker_v2/models/transaction.dart';
import 'package:expense_tracker_v2/models/budget.dart';
import 'package:expense_tracker_v2/models/contact.dart';
class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- User Operations ---
  Future<void> insertUser(User user) async {
    await _db.collection('users').doc(user.id).set(
          user.toMap(),
          SetOptions(merge: true),
        );
  }
  //for profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
  try {
    // Try to update first
    await _db.collection('users').doc(userId).update(data);
    print("DEBUG: Firestore user profile updated.");
  } catch (e) {
    // If update fails because document doesn't exist, use set with merge
    if (e.toString().contains('not-found')) {
      print("DEBUG: Document not found, creating new user document...");
      await _db.collection('users').doc(userId).set(data, SetOptions(merge: true));
    } else {
      print("DEBUG: Error updating user profile: $e");
      rethrow;
    }
  }
}
  // --- Transaction Operations ---
  Future<void> insertTransaction(Transaction transaction) async {
    await _db
        .collection('transactions')
        .doc(transaction.id)
        .set(transaction.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    await _db.collection('transactions').doc(id).delete();
  }

  /// Real-time stream of all transactions for a user
  Stream<List<Transaction>> getUserTransactions(String userId) {
    // NOTE: This will fail if the Index isn't created yet in Firebase
    return _db
        .collection('transactions')
        .where('userId', isEqualTo: userId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Transaction.fromMap(doc.data()))
            .toList());
  }

  /// Fixed: Helper to get transactions with Debug Logs
  Future<List<Transaction>> getMonthTransactions(String userId, DateTime month) async {
    try {
      print("DEBUG: Fetching transactions for userId: $userId");

      // TEMPORARY FIX: We remove the date filter to see if data exists at all.
      // If this works, the problem was the "Missing Index" or "Date Range".
      final snapshot = await _db
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          // .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(DateTime(month.year, month.month, 1)))
          // .where('date', isLessThanOrEqualTo: Timestamp.fromDate(DateTime(month.year, month.month + 1, 0)))
          .get();

      print("DEBUG: Firestore found ${snapshot.docs.length} documents for this user.");

      return snapshot.docs.map((doc) => Transaction.fromMap(doc.data())).toList();
    } catch (e) {
      print("DEBUG: Error in getMonthTransactions: $e");
      return [];
    }
  }
  //get user for 
Future<User?> getUser(String uid) async {
  try {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return User.fromMap(doc.data()!); // Ensure your User model has fromMap
    }
  } catch (e) {
    print("Error fetching user: $e");
  }
  return null;
}
  // --- Aggregate Analytics ---
  
  Future<double> getTotalIncome(String userId, DateTime month) async {
    final List<Transaction> transactions = await getMonthTransactions(userId, month);
    return transactions
        .where((t) => t.isIncome)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  Future<double> getTotalExpense(String userId, DateTime month) async {
    final List<Transaction> transactions = await getMonthTransactions(userId, month);
    return transactions
        .where((t) => !t.isIncome)
        .fold<double>(0.0, (sum, t) => sum + t.amount);
  }

  // --- Budget Operations ---
  Future<void> insertBudget(Budget budget) async {
    await _db.collection('budgets').doc(budget.id).set(budget.toMap());
  }

  Stream<List<Budget>> getUserBudgets(String userId) {
    return _db
        .collection('budgets')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Budget.fromMap(doc.data()))
            .toList());
  }

  Future<void> sendContactRequest(Contact contact) async {
  await _db.collection('contacts').doc(contact.id).set(contact.toMap());
}

/// Get all accepted contacts for a user
Stream<List<Contact>> getUserContacts(String userId) {
  return _db
      .collection('contacts')
      .where('status', isEqualTo: 'accepted')
      // We check both because a user could be the sender or the receiver
      .snapshots()
      .map((snapshot) {
        return snapshot.docs
            .map((doc) => Contact.fromMap(doc.data()))
            .where((c) => c.senderId == userId || c.receiverId == userId)
            .toList();
      });
}

/// Accept a contact request
Future<void> acceptContactRequest(String contactId) async {
  await _db.collection('contacts').doc(contactId).update({
    'status': ContactStatus.accepted.name,
  });
}
}