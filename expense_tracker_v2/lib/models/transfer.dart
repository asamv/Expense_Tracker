import 'package:cloud_firestore/cloud_firestore.dart';

enum TransferStatus { pending, claimed, failed }

class Transfer {
  final String id;
  final String senderId;
  final String receiverId;
  final double amount;
  final TransferStatus status;
  final DateTime createdAt;
  final String senderName;
  final String? senderPhotoUrl;

  Transfer({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.senderName,
    this.senderPhotoUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'amount': amount,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'senderName': senderName,
      'senderPhotoUrl': senderPhotoUrl,
    };
  }

  factory Transfer.fromMap(Map<String, dynamic> map) {
    return Transfer(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      status: TransferStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => TransferStatus.pending,
      ),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      senderName: map['senderName'] ?? 'Unknown Sender',
      senderPhotoUrl: map['senderPhotoUrl'],
    );
  }
}
