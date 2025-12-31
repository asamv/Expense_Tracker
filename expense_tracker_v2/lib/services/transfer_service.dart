import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker_v2/models/transfer.dart';

class TransferService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'transfers';

  // Create a new pending transfer
  Future<Transfer> createPendingTransfer({
    required String senderId,
    required String receiverId,
    required double amount,
    required String senderName,
    String? senderPhotoUrl,
  }) async {
    final id = _firestore.collection(_collectionName).doc().id;
    final transfer = Transfer(
      id: id,
      senderId: senderId,
      receiverId: receiverId,
      amount: amount,
      status: TransferStatus.pending,
      createdAt: DateTime.now(),
      senderName: senderName,
      senderPhotoUrl: senderPhotoUrl,
    );
    await _firestore.collection(_collectionName).doc(id).set(transfer.toMap());
    return transfer;
  }

  // Watch for pending transfers for the current user
  Stream<List<Transfer>> watchPendingTransfers(String userId) {
    return _firestore
        .collection(_collectionName)
        .where('receiverId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Transfer.fromMap(doc.data())).toList());
  }

  // Update the status of a transfer (e.g., to 'claimed')
  Future<void> updateTransferStatus(String transferId, TransferStatus newStatus) async {
    await _firestore.collection(_collectionName).doc(transferId).update({'status': newStatus.name});
  }
}
