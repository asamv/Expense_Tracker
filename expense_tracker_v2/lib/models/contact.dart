enum ContactStatus { pending, accepted, blocked }

class Contact {
  final String id;
  final String senderId;
  final String receiverId;
  final ContactStatus status;
  final DateTime createdAt;

  // Denormalized sender info
  final String senderName;
  final String? senderPhotoUrl;
  final String senderEmail;

  // Denormalized receiver info
  final String receiverName;
  final String? receiverPhotoUrl;
  final String receiverEmail;

  Contact({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.status,
    required this.createdAt,
    required this.senderName,
    this.senderPhotoUrl,
    required this.senderEmail,
    required this.receiverName,
    this.receiverPhotoUrl,
    required this.receiverEmail,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'senderId': senderId,
      'receiverId': receiverId,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'senderName': senderName,
      'senderPhotoUrl': senderPhotoUrl,
      'senderEmail': senderEmail,
      'receiverName': receiverName,
      'receiverPhotoUrl': receiverPhotoUrl,
      'receiverEmail': receiverEmail,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      status: ContactStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ContactStatus.pending,
      ),
      createdAt: DateTime.parse(map['createdAt']),
      senderName: map['senderName'] ?? 'Unknown',
      senderPhotoUrl: map['senderPhotoUrl'],
      senderEmail: map['senderEmail'] ?? '',
      receiverName: map['receiverName'] ?? 'Unknown',
      receiverPhotoUrl: map['receiverPhotoUrl'],
      receiverEmail: map['receiverEmail'] ?? '',
    );
  }
}
