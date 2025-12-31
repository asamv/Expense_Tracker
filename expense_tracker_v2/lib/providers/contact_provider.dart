import 'dart:async';
import 'package:expense_tracker_v2/models/notification.dart' as app_notification;
import 'package:expense_tracker_v2/models/user.dart' as my_user;
import 'package:expense_tracker_v2/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker_v2/models/contact.dart';
import 'package:uuid/uuid.dart';

class ContactProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final NotificationService _notificationService = NotificationService();
  StreamSubscription? _contactsSubscription;
  List<Contact> _contacts = [];
  my_user.User? _user;
  bool _isLoading = false;

  List<Contact> get contacts => _contacts;
  bool get isLoading => _isLoading;

  void updateUser(my_user.User? user) {
    if (user != null && _user?.id != user.id) {
      _user = user;
      watchContacts(user.id);
    } else if (user == null) {
      _user = null;
      _contactsSubscription?.cancel();
      _contacts = [];
      notifyListeners();
    }
  }

  Future<void> sendRequestByEmail(my_user.User me, String targetEmail) async {
    _isLoading = true;
    notifyListeners();
    try {
      final userQuery = await _db.collection('users').where('email', isEqualTo: targetEmail).limit(1).get();
      if (userQuery.docs.isEmpty) throw Exception("User not found with email $targetEmail");
      await _createContactRequest(me, userQuery.docs.first);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendRequestById(my_user.User me, String targetId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final userDoc = await _db.collection('users').doc(targetId).get();
      if (!userDoc.exists) throw Exception("User not found with ID $targetId");
      await _createContactRequest(me, userDoc);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _createContactRequest(my_user.User me, DocumentSnapshot targetUserDoc) async {
    final targetData = targetUserDoc.data() as Map<String, dynamic>;
    final contact = Contact(
      id: const Uuid().v4(),
      senderId: me.id,
      receiverId: targetUserDoc.id,
      status: ContactStatus.pending,
      createdAt: DateTime.now(),
      senderName: me.displayName ?? 'User',
      senderEmail: me.email,
      senderPhotoUrl: me.photoUrl,
      receiverName: targetData['displayName'] ?? 'User',
      receiverEmail: targetData['email'],
      receiverPhotoUrl: targetData['photoUrl'],
    );
    await _db.collection('contacts').doc(contact.id).set(contact.toMap());

    await _notificationService.createNotification(
      userId: targetUserDoc.id,
      type: app_notification.NotificationType.contactRequest,
      title: 'New Contact Request',
      body: '${me.displayName ?? 'A user'} wants to connect with you.',
      relatedId: contact.id,
    );
  }

  void watchContacts(String userId) {
    _contactsSubscription?.cancel();
    _contactsSubscription = _db
        .collection('contacts')
        .where(Filter.or(Filter('senderId', isEqualTo: userId), Filter('receiverId', isEqualTo: userId)))
        .snapshots()
        .listen((snapshot) {
      _contacts = snapshot.docs.map((doc) => Contact.fromMap(doc.data())).toList();
      notifyListeners();
    });
  }

  Future<void> acceptRequest(String contactId) async {
    await _db.collection('contacts').doc(contactId).update({'status': 'accepted'});
  }

  Future<void> deleteContact(String contactId) async {
    await _db.collection('contacts').doc(contactId).delete();
  }

  @override
  void dispose() {
    _contactsSubscription?.cancel();
    super.dispose();
  }
}
