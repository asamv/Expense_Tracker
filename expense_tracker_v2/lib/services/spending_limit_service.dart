import 'package:cloud_firestore/cloud_firestore.dart';

class SpendingLimitService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> setSpendingLimit(String userId, double limit) async {
    await _db.collection('users').doc(userId).update({'spendingLimit': limit});
  }
}
